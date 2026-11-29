// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Labels for per-device scroll direction. English only for now; every
/// language falls back to it.
struct DeviceScrollStrings {
    let name: String
    let hubDescription: String
    let enable: String
    let caption: String
    let activeNow: String
    let devicesTitle: String
    let devicesCaption: String
    let noDevices: String
    let followSystem: String
    let natural: String
    let standard: String
    let trackpad: String
    let mouse: String
    let systemNow: String
    let globalInvertNote: String

    func direction(_ value: DeviceScrollDirection) -> String {
        switch value {
        case .followSystem: return followSystem
        case .natural: return natural
        case .standard: return standard
        }
    }
}

extension FeatureStrings {
    static func deviceScroll(_ language: AppLanguage) -> DeviceScrollStrings { .enUS }
}

extension DeviceScrollStrings {
    static let enUS = DeviceScrollStrings(
        name: "Scroll direction per device",
        hubDescription: "Pick the scroll direction for each mouse and trackpad",
        enable: "Set scroll direction per device",
        caption: "Every connected mouse and trackpad gets its own direction. Natural moves the content with your fingers; Standard moves it the classic wheel way.",
        activeNow: "Applying device directions",
        devicesTitle: "Connected devices",
        devicesCaption: "Devices appear as they connect. A device set to Follow macOS uses System Settings › Trackpad / Mouse › Natural scrolling.",
        noDevices: "No mouse or trackpad found.",
        followSystem: "Follow macOS",
        natural: "Natural",
        standard: "Standard",
        trackpad: "Trackpad",
        mouse: "Mouse",
        systemNow: "macOS is set to %@ right now.",
        globalInvertNote: "While this is on, Invert mouse scrolling steps aside so a mouse is never turned twice.")
}
