// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import Combine
import Foundation

extension KeyboardHapticsStrength {
    /// Closest public pattern when the private actuator is unavailable.
    var fallbackPattern: NSHapticFeedbackManager.FeedbackPattern {
        switch self {
        case .light: return .alignment
        case .medium: return .generic
        case .strong: return .levelChange
        }
    }
}

/// Taps the Force Touch trackpad when keys are pressed. Mac keyboards have no
/// actuator of their own, so the trackpad is the only surface that can answer;
/// it is felt only while a finger or palm rests on it.
///
/// Listening uses NSEvent monitors, which only observe: a key press can never
/// be delayed or swallowed by this feature. Both monitors need Accessibility.
final class KeyboardHapticsService: ObservableObject {
    static let shared = KeyboardHapticsService()

    @Published private(set) var isRunning = false

    private var globalMonitor: Any?
    private var localMonitor: Any?
    private var mode = KeyboardHapticsMode.fallback
    private var strength = KeyboardHapticsStrength.fallback

    private init() {}

    var usesPreciseActuator: Bool { TrackpadActuator.shared.isAvailable }

    func syncWithPreferences() {
        let defaults = UserDefaults.standard
        mode = KeyboardHapticsMode.sanitized(defaults.string(forKey: DefaultsKey.keyboardHapticsMode))
        strength = KeyboardHapticsStrength.sanitized(defaults.string(forKey: DefaultsKey.keyboardHapticsStrength))
        let wanted = AppFeature.keyboardHaptics.isAvailable
            && defaults.bool(forKey: DefaultsKey.keyboardHapticsEnabled)
        if wanted && AXIsProcessTrusted() {
            start()
        } else {
            stop()
        }
    }

    func suspend() {
        stop()
    }

    /// One tap at the given strength, for the Settings preview button.
    func preview(_ strength: KeyboardHapticsStrength) {
        TrackpadActuator.shared.tap(strength)
    }

    private func start() {
        guard globalMonitor == nil else { return }
        let mask: NSEvent.EventTypeMask = [.keyDown, .flagsChanged]
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: mask) { [weak self] event in
            self?.handle(event)
        }
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: mask) { [weak self] event in
            self?.handle(event)
            return event
        }
        isRunning = globalMonitor != nil
    }

    private func stop() {
        if let globalMonitor { NSEvent.removeMonitor(globalMonitor) }
        if let localMonitor { NSEvent.removeMonitor(localMonitor) }
        globalMonitor = nil
        localMonitor = nil
        isRunning = false
    }

    private func handle(_ event: NSEvent) {
        let kind: KeyboardHapticsSupport.Kind = event.type == .flagsChanged ? .flagsChanged : .keyDown
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        guard KeyboardHapticsSupport.shouldTap(
            mode: mode,
            kind: kind,
            keyCode: event.keyCode,
            isRepeat: kind == .keyDown && event.isARepeat,
            commandControlOrOption: !flags.isDisjoint(with: [.command, .control, .option])
        ) else { return }
        TrackpadActuator.shared.tap(strength)
    }
}

/// The built-in trackpad's haptic engine through MultitouchSupport, loaded
/// with dlopen/dlsym so a macOS without these symbols falls back to the public
/// NSHapticFeedbackManager instead of crashing.
final class TrackpadActuator {
    static let shared = TrackpadActuator()

    private typealias CreateListFn = @convention(c) () -> Unmanaged<CFArray>?
    private typealias GetDeviceIDFn = @convention(c) (UnsafeMutableRawPointer, UnsafeMutablePointer<UInt64>) -> Int32
    private typealias CreateActuatorFn = @convention(c) (UInt64) -> Unmanaged<CFTypeRef>?
    private typealias OpenFn = @convention(c) (CFTypeRef) -> Int32
    private typealias ActuateFn = @convention(c) (CFTypeRef, Int32, UInt32, Float, Float) -> Int32

    private static let handle: UnsafeMutableRawPointer? = dlopen(
        "/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport", RTLD_NOW)

    private let createList: CreateListFn? = TrackpadActuator.symbol("MTDeviceCreateList")
    private let getDeviceID: GetDeviceIDFn? = TrackpadActuator.symbol("MTDeviceGetDeviceID")
    private let createActuator: CreateActuatorFn? = TrackpadActuator.symbol("MTActuatorCreateFromDeviceID")
    private let open: OpenFn? = TrackpadActuator.symbol("MTActuatorOpen")
    private let actuate: ActuateFn? = TrackpadActuator.symbol("MTActuatorActuate")

    private var actuator: CFTypeRef?
    private var triedOpening = false

    private init() {}

    var isAvailable: Bool { openActuator() != nil }

    func tap(_ strength: KeyboardHapticsStrength) {
        if let actuator = openActuator(), let actuate,
           actuate(actuator, strength.actuationID, 0, 0, 0) == 0 {
            return
        }
        NSHapticFeedbackManager.defaultPerformer.perform(strength.fallbackPattern, performanceTime: .now)
    }

    /// The first multitouch device that opens as an actuator: the built-in
    /// trackpad, or a Magic Trackpad 2.
    private func openActuator() -> CFTypeRef? {
        if let actuator { return actuator }
        guard !triedOpening else { return nil }
        triedOpening = true
        guard let createList, let getDeviceID, let createActuator, let open, actuate != nil,
              let devices = createList()?.takeRetainedValue() else { return nil }
        for index in 0..<CFArrayGetCount(devices) {
            guard let raw = CFArrayGetValueAtIndex(devices, index) else { continue }
            var deviceID: UInt64 = 0
            guard getDeviceID(UnsafeMutableRawPointer(mutating: raw), &deviceID) == 0, deviceID != 0,
                  let candidate = createActuator(deviceID)?.takeRetainedValue() else { continue }
            if open(candidate) == 0 {
                actuator = candidate
                return candidate
            }
        }
        return nil
    }

    private static func symbol<T>(_ name: String) -> T? {
        guard let handle, let raw = dlsym(handle, name) else { return nil }
        return unsafeBitCast(raw, to: T.self)
    }
}
