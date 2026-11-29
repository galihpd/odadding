// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Combine
import Foundation
import IOKit.hid

/// Lists the connected mice and trackpads and remembers which one sent input
/// last, so a scroll event can be matched to the device that made it.
final class PointingDeviceMonitor: ObservableObject {
    static let shared = PointingDeviceMonitor()

    @Published private(set) var devices: [PointingDevice] = []

    private var manager: IOHIDManager?
    private let lock = NSLock()
    private var snapshot: [PointingDevice] = []
    private var lastActive: (id: String, time: UInt64)?
    private var ids: [IOHIDDevice: String] = [:]

    private init() {}

    var isRunning: Bool { manager != nil }

    /// Main thread.
    func start() {
        guard manager == nil else { return }
        let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        let matches: [[String: Int]] = [
            [kIOHIDDeviceUsagePageKey: kHIDPage_GenericDesktop, kIOHIDDeviceUsageKey: kHIDUsage_GD_Mouse],
            [kIOHIDDeviceUsagePageKey: kHIDPage_GenericDesktop, kIOHIDDeviceUsageKey: kHIDUsage_GD_Pointer],
            [kIOHIDDeviceUsagePageKey: kHIDPage_Digitizer, kIOHIDDeviceUsageKey: kHIDUsage_Dig_TouchPad],
        ]
        IOHIDManagerSetDeviceMatchingMultiple(manager, matches as CFArray)
        let context = Unmanaged.passUnretained(self).toOpaque()
        IOHIDManagerRegisterDeviceMatchingCallback(manager, { context, _, _, _ in
            guard let context else { return }
            Unmanaged<PointingDeviceMonitor>.fromOpaque(context).takeUnretainedValue().rebuild()
        }, context)
        IOHIDManagerRegisterDeviceRemovalCallback(manager, { context, _, _, _ in
            guard let context else { return }
            Unmanaged<PointingDeviceMonitor>.fromOpaque(context).takeUnretainedValue().rebuild()
        }, context)
        IOHIDManagerRegisterInputValueCallback(manager, { context, _, _, value in
            guard let context else { return }
            let device = IOHIDElementGetDevice(IOHIDValueGetElement(value))
            Unmanaged<PointingDeviceMonitor>.fromOpaque(context).takeUnretainedValue().noteInput(from: device)
        }, context)
        IOHIDManagerScheduleWithRunLoop(manager, CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue)
        IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        self.manager = manager
        rebuild()
    }

    /// Main thread.
    func stop() {
        guard let manager else { return }
        IOHIDManagerUnscheduleFromRunLoop(manager, CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue)
        IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        self.manager = nil
        lock.withLock { lastActive = nil; ids = [:]; snapshot = [] }
        devices = []
    }

    /// Any thread: the device list and the most recent input, for the tap.
    func current() -> (devices: [PointingDevice], lastActive: (id: String, ageSeconds: Double)?) {
        lock.withLock {
            let age = lastActive.map { (id: $0.id, ageSeconds: Double(Self.now() &- $0.time) / 1_000_000_000) }
            return (snapshot, age)
        }
    }

    private func noteInput(from device: IOHIDDevice) {
        lock.withLock {
            guard let id = ids[device] else { return }
            lastActive = (id, Self.now())
        }
    }

    private func rebuild() {
        guard let manager, let set = IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice> else {
            lock.withLock { ids = [:]; snapshot = [] }
            devices = []
            return
        }
        var byID: [String: PointingDevice] = [:]
        var map: [IOHIDDevice: String] = [:]
        for device in set {
            func int(_ key: String) -> Int? { IOHIDDeviceGetProperty(device, key as CFString) as? Int }
            func string(_ key: String) -> String? { IOHIDDeviceGetProperty(device, key as CFString) as? String }
            let name = string(kIOHIDProductKey) ?? "Pointing device"
            let usagePage = int(kIOHIDPrimaryUsagePageKey) ?? 0
            let usage = int(kIOHIDPrimaryUsageKey) ?? 0
            let transport = string(kIOHIDTransportKey) ?? ""
            let builtIn = (IOHIDDeviceGetProperty(device, "Built-In" as CFString) as? Bool) ?? false
                || transport == "SPI" || transport == "FIFO"
            let looksLikeTrackpad = (usagePage == kHIDPage_Digitizer && usage == kHIDUsage_Dig_TouchPad)
                || name.localizedCaseInsensitiveContains("trackpad")
            let id = DeviceScrollDirectionSupport.deviceID(vendorID: int(kIOHIDVendorIDKey) ?? 0,
                                                           productID: int(kIOHIDProductIDKey) ?? 0,
                                                           serial: string(kIOHIDSerialNumberKey),
                                                           locationID: int(kIOHIDLocationIDKey))
            map[device] = id
            // One physical device shows up once per interface; keep the
            // trackpad reading when any interface says so.
            if let existing = byID[id], existing.kind == .trackpad || !looksLikeTrackpad { continue }
            byID[id] = PointingDevice(id: id, name: builtIn && looksLikeTrackpad ? "Built-in Trackpad" : name,
                                      kind: looksLikeTrackpad ? .trackpad : .mouse, isBuiltIn: builtIn)
        }
        let list = byID.values.sorted {
            ($0.kind == .trackpad ? 0 : 1, $0.isBuiltIn ? 0 : 1, $0.name) <
                ($1.kind == .trackpad ? 0 : 1, $1.isBuiltIn ? 0 : 1, $1.name)
        }
        lock.withLock { ids = map; snapshot = list }
        devices = list
    }

    private static func now() -> UInt64 { clock_gettime_nsec_np(CLOCK_UPTIME_RAW) }
}
