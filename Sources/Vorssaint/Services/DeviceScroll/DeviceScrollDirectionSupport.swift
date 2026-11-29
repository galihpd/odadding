// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// The scroll direction one pointing device should have. Raw values are persisted.
enum DeviceScrollDirection: String, CaseIterable, Identifiable {
    /// Whatever macOS's Natural scrolling setting says.
    case followSystem
    /// Content moves with the fingers (macOS "Natural").
    case natural
    /// Content moves against the fingers, the classic wheel direction.
    case standard

    var id: String { rawValue }
}

/// A connected mouse or trackpad, as the settings list shows it.
struct PointingDevice: Identifiable, Hashable {
    enum Kind: String { case mouse, trackpad }

    /// Stable across reconnects: vendor, product and serial (or location when
    /// a device reports no serial).
    let id: String
    let name: String
    let kind: Kind
    let isBuiltIn: Bool
}

enum DeviceScrollDirectionSupport {
    /// Whether an event from a device wanting `desired` must be turned around,
    /// given that macOS already applied its own Natural scrolling setting.
    static func shouldFlip(desired: DeviceScrollDirection, systemNatural: Bool) -> Bool {
        switch desired {
        case .followSystem: return false
        case .natural: return !systemNatural
        case .standard: return systemNatural
        }
    }

    /// Stored as "deviceID=direction" entries joined by newlines; device ids
    /// never contain either separator.
    static func decode(_ raw: String?) -> [String: DeviceScrollDirection] {
        var out: [String: DeviceScrollDirection] = [:]
        for line in (raw ?? "").split(separator: "\n") {
            let parts = line.split(separator: "=", maxSplits: 1).map(String.init)
            guard parts.count == 2, !parts[0].isEmpty,
                  let direction = DeviceScrollDirection(rawValue: parts[1]),
                  direction != .followSystem else { continue }
            out[parts[0]] = direction
        }
        return out
    }

    static func encode(_ map: [String: DeviceScrollDirection]) -> String {
        map.filter { $0.value != .followSystem }
            .sorted { $0.key < $1.key }
            .map { "\($0.key)=\($0.value.rawValue)" }
            .joined(separator: "\n")
    }

    static func deviceID(vendorID: Int, productID: Int, serial: String?, locationID: Int?) -> String {
        let tail: String
        if let serial, !serial.isEmpty {
            tail = serial.filter { !$0.isNewline && $0 != "=" }
        } else {
            tail = "loc\(locationID ?? 0)"
        }
        return "\(vendorID):\(productID):\(tail)"
    }

    /// Which device a scroll event most likely came from: the device that
    /// sent HID input most recently, when that was moments ago; otherwise the
    /// first device of the kind the event looks like (gesture phases mean a
    /// touch surface).
    static func attribute(lastActive: (id: String, ageSeconds: Double)?,
                          hasGesturePhase: Bool,
                          devices: [PointingDevice]) -> String? {
        if let lastActive, lastActive.ageSeconds <= 0.5,
           devices.contains(where: { $0.id == lastActive.id }) {
            return lastActive.id
        }
        let kind: PointingDevice.Kind = hasGesturePhase ? .trackpad : .mouse
        return devices.first(where: { $0.kind == kind })?.id
    }
}
