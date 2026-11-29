// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Labels for the Windows-style switcher options. English only for now;
/// every language falls back to it.
struct SwitcherPeekStrings {
    let windowsStyleTitle: String
    let windowsStyleCaption: String
    let livePeekTitle: String
    let livePeekCaption: String
}

extension FeatureStrings {
    static func switcherPeek(_ language: AppLanguage) -> SwitcherPeekStrings { .enUS }
}

extension SwitcherPeekStrings {
    static let enUS = SwitcherPeekStrings(
        windowsStyleTitle: "Windows-style previews",
        windowsStyleCaption: "Puts the app icon and window title above each thumbnail, like Alt-Tab on Windows. Applies to the Window previews layout.",
        livePeekTitle: "Peek at the highlighted window",
        livePeekCaption: "Dims the screen and shows the highlighted window at its real place and size while you switch. Needs Screen Recording.")
}
