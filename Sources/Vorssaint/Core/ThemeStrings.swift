// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Labels for the theme colors on the Appearance page. English only for now;
/// every language falls back to it.
struct ThemeStrings {
    let colorsTitle: String
    let accentTitle: String
    let accentCaption: String
    let accentDefault: String
    let menuBarIconTitle: String
    let menuBarIconCaption: String
    let menuBarIconDefault: String
    let customColor: String
}

extension FeatureStrings {
    static func theme(_ language: AppLanguage) -> ThemeStrings { .enUS }
}

extension ThemeStrings {
    static let enUS = ThemeStrings(
        colorsTitle: "Colors",
        accentTitle: "Accent color",
        accentCaption: "Buttons, switches, selections and highlights in Odadding’s windows and panel.",
        accentDefault: "Mac accent",
        menuBarIconTitle: "Menu bar icon",
        menuBarIconCaption: "The Odadding icon in the menu bar while Keep Awake is off. Default follows the menu bar’s light or dark look.",
        menuBarIconDefault: "Default",
        customColor: "Custom color")
}
