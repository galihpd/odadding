// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// How hard the trackpad taps. Raw values are persisted.
enum KeyboardHapticsStrength: String, CaseIterable, Identifiable {
    case light, medium, strong

    var id: String { rawValue }

    static let fallback: KeyboardHapticsStrength = .medium

    static func sanitized(_ raw: String?) -> KeyboardHapticsStrength {
        raw.flatMap(KeyboardHapticsStrength.init(rawValue:)) ?? fallback
    }

    /// MultitouchSupport actuation waveforms, weakest to strongest; the same
    /// ids every trackpad haptics utility has relied on for years.
    var actuationID: Int32 {
        switch self {
        case .light: return 3
        case .medium: return 4
        case .strong: return 6
        }
    }
}

/// Which key presses tap the trackpad. Raw values are persisted.
enum KeyboardHapticsMode: String, CaseIterable, Identifiable {
    case allKeys, specialKeys, shortcuts, capsLock

    var id: String { rawValue }

    static let fallback: KeyboardHapticsMode = .allKeys

    static func sanitized(_ raw: String?) -> KeyboardHapticsMode {
        raw.flatMap(KeyboardHapticsMode.init(rawValue:)) ?? fallback
    }
}

/// The pure decision of whether one key event earns a tap, kept apart from
/// AppKit so it can be tested without a keyboard.
enum KeyboardHapticsSupport {
    /// Return, keypad Enter, Delete, Forward Delete, Space, Tab and Escape.
    static let specialKeyCodes: Set<UInt16> = [36, 76, 51, 117, 49, 48, 53]
    static let capsLockKeyCode: UInt16 = 57

    enum Kind { case keyDown, flagsChanged }

    static func shouldTap(mode: KeyboardHapticsMode,
                          kind: Kind,
                          keyCode: UInt16,
                          isRepeat: Bool,
                          commandControlOrOption: Bool) -> Bool {
        if isRepeat { return false }
        switch (mode, kind) {
        case (.capsLock, .flagsChanged):
            return keyCode == capsLockKeyCode
        case (.capsLock, .keyDown), (_, .flagsChanged):
            return false
        case (.allKeys, .keyDown):
            return true
        case (.specialKeys, .keyDown):
            return specialKeyCodes.contains(keyCode)
        case (.shortcuts, .keyDown):
            return commandControlOrOption
        }
    }
}
