// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Labels for Keyboard haptics. English only for now; every language falls
/// back to it.
struct KeyboardHapticsStrings {
    let name: String
    let hubDescription: String
    let enable: String
    let caption: String
    let activeNow: String
    let strengthLabel: String
    let strengthLight: String
    let strengthMedium: String
    let strengthStrong: String
    let tryButton: String
    let modeLabel: String
    let modeAllKeys: String
    let modeSpecialKeys: String
    let modeShortcuts: String
    let modeCapsLock: String
    let modeCaption: String
    let fallbackNote: String

    func strength(_ value: KeyboardHapticsStrength) -> String {
        switch value {
        case .light: return strengthLight
        case .medium: return strengthMedium
        case .strong: return strengthStrong
        }
    }

    func mode(_ value: KeyboardHapticsMode) -> String {
        switch value {
        case .allKeys: return modeAllKeys
        case .specialKeys: return modeSpecialKeys
        case .shortcuts: return modeShortcuts
        case .capsLock: return modeCapsLock
        }
    }
}

extension FeatureStrings {
    static func keyboardHaptics(_ language: AppLanguage) -> KeyboardHapticsStrings { .enUS }
}

extension KeyboardHapticsStrings {
    static let enUS = KeyboardHapticsStrings(
        name: "Keyboard haptics",
        hubDescription: "The trackpad taps back as you type",
        enable: "Tap the trackpad on key presses",
        caption: "Mac keyboards have no haptic motor, so the Force Touch trackpad answers instead. You feel it while a finger or palm rests on the trackpad.",
        activeNow: "Listening for key presses",
        strengthLabel: "Strength",
        strengthLight: "Light",
        strengthMedium: "Medium",
        strengthStrong: "Strong",
        tryButton: "Try it",
        modeLabel: "Tap on",
        modeAllKeys: "Every key",
        modeSpecialKeys: "Return, Delete, Space, Tab and Esc",
        modeShortcuts: "Shortcuts with ⌘, ⌃ or ⌥",
        modeCapsLock: "Caps Lock on and off",
        modeCaption: "Held keys never repeat the tap.",
        fallbackNote: "This Mac’s trackpad engine could not be opened, so a standard system haptic is used and strength has less effect.")
}
