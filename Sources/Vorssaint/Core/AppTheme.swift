// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import SwiftUI

/// User-picked theme colors. A stored value is empty for "follow the system",
/// a preset name, or a "#RRGGBB" hex string for a custom color.
enum AppThemeColor {
    struct Preset: Identifiable {
        let id: String
        let title: String
        let color: NSColor
    }

    static let presets: [Preset] = [
        Preset(id: "blue", title: "Blue", color: .systemBlue),
        Preset(id: "purple", title: "Purple", color: .systemPurple),
        Preset(id: "pink", title: "Pink", color: .systemPink),
        Preset(id: "red", title: "Red", color: .systemRed),
        Preset(id: "orange", title: "Orange", color: .systemOrange),
        Preset(id: "yellow", title: "Yellow", color: .systemYellow),
        Preset(id: "green", title: "Green", color: .systemGreen),
        Preset(id: "teal", title: "Teal", color: .systemTeal),
        Preset(id: "indigo", title: "Indigo", color: .systemIndigo),
        Preset(id: "graphite", title: "Graphite", color: .systemGray),
    ]

    /// nil means "follow the system" (or an unreadable stored value).
    static func resolve(_ raw: String?) -> NSColor? {
        guard let raw, !raw.isEmpty else { return nil }
        if let preset = presets.first(where: { $0.id == raw }) { return preset.color }
        return color(hex: raw)
    }

    static func isCustom(_ raw: String) -> Bool {
        raw.hasPrefix("#") && color(hex: raw) != nil
    }

    static func hex(_ color: NSColor) -> String {
        let rgb = color.usingColorSpace(.sRGB) ?? .systemBlue
        let r = Int((rgb.redComponent * 255).rounded())
        let g = Int((rgb.greenComponent * 255).rounded())
        let b = Int((rgb.blueComponent * 255).rounded())
        return String(format: "#%02X%02X%02X", r, g, b)
    }

    static func color(hex raw: String) -> NSColor? {
        var text = raw.trimmingCharacters(in: .whitespaces)
        guard text.hasPrefix("#") else { return nil }
        text.removeFirst()
        guard text.count == 6, let value = UInt32(text, radix: 16) else { return nil }
        return NSColor(srgbRed: CGFloat((value >> 16) & 0xFF) / 255,
                       green: CGFloat((value >> 8) & 0xFF) / 255,
                       blue: CGFloat(value & 0xFF) / 255,
                       alpha: 1)
    }

    static var accentRaw: String {
        UserDefaults.standard.string(forKey: DefaultsKey.appAccentColor) ?? ""
    }

    static var menuBarIconRaw: String {
        UserDefaults.standard.string(forKey: DefaultsKey.menuBarIconColor) ?? ""
    }

    /// The menu bar glyph color, nil to keep the template glyph that follows
    /// the menu bar's own light or dark look.
    static var menuBarIconColor: NSColor? { resolve(menuBarIconRaw) }
}

extension NSColor {
    /// The app's accent: the color picked in Appearance, else the Mac's accent.
    static var appAccent: NSColor {
        AppThemeColor.resolve(AppThemeColor.accentRaw) ?? .controlAccentColor
    }
}

extension Color {
    /// The app's accent: the color picked in Appearance, else the Mac's accent.
    static var appAccent: Color {
        if let picked = AppThemeColor.resolve(AppThemeColor.accentRaw) { return Color(nsColor: picked) }
        return .accentColor
    }
}

private struct AppThemedModifier: ViewModifier {
    let rebuildsOnChange: Bool
    @AppStorage(DefaultsKey.appAccentColor) private var accentRaw = ""

    @ViewBuilder
    func body(content: Content) -> some View {
        // Views read Color.appAccent directly, so a new pick rebuilds the tree
        // instead of waiting for each view to redraw on its own. Settings opts
        // out: rebuilding there would tear down the color picker mid-drag, and
        // its pages are rebuilt on every visit anyway.
        if rebuildsOnChange {
            content.tint(Color.appAccent).id(accentRaw)
        } else {
            content.tint(Color.appAccent)
        }
    }
}

extension View {
    /// Applies the accent picked in Appearance to a window's root view.
    func appThemed(rebuildsOnChange: Bool = true) -> some View {
        modifier(AppThemedModifier(rebuildsOnChange: rebuildsOnChange))
    }
}
