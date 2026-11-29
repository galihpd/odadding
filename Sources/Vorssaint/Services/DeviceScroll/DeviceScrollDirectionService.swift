// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import ApplicationServices
import Combine
import CoreGraphics
import Foundation

/// Scroll direction per mouse and trackpad. Each device can follow macOS,
/// or be pinned to Natural or Standard; events from a device whose choice
/// differs from macOS's own setting are turned around.
///
/// The flip happens in a tap at the HID stage, before every other scroll tap,
/// so smooth and linear scrolling downstream see the corrected direction. The
/// global "Invert mouse scrolling" switch steps aside while this is on, or a
/// mouse would be turned twice. Requires Accessibility.
final class DeviceScrollDirectionService: ObservableObject {
    static let shared = DeviceScrollDirectionService()

    @Published private(set) var isRunning = false
    @Published private(set) var choices: [String: DeviceScrollDirection] = [:]

    private let lock = NSLock()
    private var choiceSnapshot: [String: DeviceScrollDirection] = [:]
    private var systemNatural = true
    private var tap: CFMachPort?
    private var tapThread: Thread?
    private var tapRunLoop: CFRunLoop?

    private init() {
        choices = DeviceScrollDirectionSupport.decode(
            UserDefaults.standard.string(forKey: DefaultsKey.deviceScrollDirections))
        choiceSnapshot = choices
    }

    static var isWanted: Bool {
        AppFeature.deviceScrollDirection.isAvailable
            && UserDefaults.standard.bool(forKey: DefaultsKey.deviceScrollDirectionEnabled)
    }

    /// macOS's Natural scrolling switch; on unless the user turned it off.
    static var systemNaturalScrolling: Bool {
        (UserDefaults.standard.object(forKey: "com.apple.swipescrolldirection") as? Bool) ?? true
    }

    func direction(for deviceID: String) -> DeviceScrollDirection {
        choices[deviceID] ?? .followSystem
    }

    func setDirection(_ direction: DeviceScrollDirection, for deviceID: String) {
        var next = choices
        next[deviceID] = direction == .followSystem ? nil : direction
        choices = next
        UserDefaults.standard.set(DeviceScrollDirectionSupport.encode(next),
                                  forKey: DefaultsKey.deviceScrollDirections)
        lock.withLock { choiceSnapshot = next }
    }

    /// Main thread.
    func syncWithPreferences() {
        let wanted = Self.isWanted
        lock.withLock { systemNatural = Self.systemNaturalScrolling }
        // The list is useful in Settings even before Accessibility is granted.
        if AppFeature.deviceScrollDirection.isAvailable {
            PointingDeviceMonitor.shared.start()
        } else {
            PointingDeviceMonitor.shared.stop()
        }
        if wanted && AXIsProcessTrusted() && SessionActivity.shared.isActive {
            startTap()
        } else {
            stopTap()
        }
        // Lets the global wheel inverter step aside, or back in.
        ScrollInverter.shared.syncWithPreferences()
    }

    func suspend() {
        stopTap()
    }

    private func startTap() {
        guard tapThread == nil else { return }
        let thread = Thread { [weak self] in self?.runTap() }
        thread.name = "Odadding device scroll direction"
        thread.qualityOfService = .userInteractive
        tapThread = thread
        thread.start()
        isRunning = true
    }

    private func stopTap() {
        guard tapThread != nil else { return }
        let (port, loop) = lock.withLock { (tap, tapRunLoop) }
        if let port { CGEvent.tapEnable(tap: port, enable: false); CFMachPortInvalidate(port) }
        if let loop { CFRunLoopStop(loop) }
        lock.withLock { tap = nil; tapRunLoop = nil }
        tapThread = nil
        isRunning = false
    }

    private func runTap() {
        let mask = CGEventMask(1) << CGEventType.scrollWheel.rawValue
        guard let port = CGEvent.tapCreate(
            tap: .cghidEventTap, place: .headInsertEventTap, options: .defaultTap,
            eventsOfInterest: mask,
            callback: { _, type, event, refcon in
                guard let refcon else { return Unmanaged.passUnretained(event) }
                return Unmanaged<DeviceScrollDirectionService>.fromOpaque(refcon)
                    .takeUnretainedValue().handle(type: type, event: event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()) else {
            DispatchQueue.main.async { [weak self] in
                self?.tapThread = nil
                self?.isRunning = false
            }
            return
        }
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, port, 0)
        let loop = CFRunLoopGetCurrent()
        CFRunLoopAddSource(loop, source, .commonModes)
        lock.withLock { tap = port; tapRunLoop = loop }
        CGEvent.tapEnable(tap: port, enable: true)
        CFRunLoopRun()
    }

    private func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let port = lock.withLock({ tap }) { CGEvent.tapEnable(tap: port, enable: true) }
            return Unmanaged.passUnretained(event)
        }
        guard type == .scrollWheel,
              event.getIntegerValueField(.eventSourceUserData) != ScrollWheelSupport.syntheticTag
        else { return Unmanaged.passUnretained(event) }

        let (choices, natural) = lock.withLock { (choiceSnapshot, systemNatural) }
        guard !choices.isEmpty else { return Unmanaged.passUnretained(event) }
        let state = PointingDeviceMonitor.shared.current()
        let hasPhase = event.getIntegerValueField(.scrollWheelEventScrollPhase) != 0
            || event.getIntegerValueField(.scrollWheelEventMomentumPhase) != 0
        guard let deviceID = DeviceScrollDirectionSupport.attribute(lastActive: state.lastActive,
                                                                    hasGesturePhase: hasPhase,
                                                                    devices: state.devices),
              DeviceScrollDirectionSupport.shouldFlip(desired: choices[deviceID] ?? .followSystem,
                                                      systemNatural: natural)
        else { return Unmanaged.passUnretained(event) }

        ScrollWheelSupport.applyDirection(
            to: event,
            isContinuous: event.getIntegerValueField(.scrollWheelEventIsContinuous) != 0,
            invertVertical: true, invertHorizontal: true, horizontalModifier: nil)
        return Unmanaged.passUnretained(event)
    }
}
