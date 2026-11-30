// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import SwiftUI

/// A tick ruler for the Keep awake duration, styled after the notch timer:
/// one tick every 15 minutes up to 8 hours, then ∞. Click or drag to pick.
struct KeepAwakeDurationRuler: View {
    /// Minutes; 0 is indefinite.
    @Binding var minutes: Int
    @Environment(\.isEnabled) private var isEnabled

    static let steps: [Int] = Array(stride(from: 15, through: 480, by: 15)) + [0]

    private static let inset: CGFloat = 9
    private static let labelHeight: CGFloat = 14
    private static let tickTop: CGFloat = 18
    private static let tickHeight: CGFloat = 26
    private static let height: CGFloat = 54

    private var selectedIndex: Int {
        Self.steps.firstIndex(of: minutes) ?? Self.steps.count - 1
    }

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                draw(in: &context, size: size)
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                select(index(at: value.location.x, width: geo.size.width))
            })
        }
        .frame(height: Self.height)
        .accessibilityElement()
        .accessibilityLabel("Duration")
        .accessibilityValue(Self.label(for: minutes))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: select(selectedIndex + 1)
            case .decrement: select(selectedIndex - 1)
            @unknown default: break
            }
        }
    }

    private func x(of index: Int, width: CGFloat) -> CGFloat {
        let span = width - Self.inset * 2
        return Self.inset + span * CGFloat(index) / CGFloat(Self.steps.count - 1)
    }

    private func index(at x: CGFloat, width: CGFloat) -> Int {
        let span = max(1, width - Self.inset * 2)
        let raw = (x - Self.inset) / span * CGFloat(Self.steps.count - 1)
        return Int(raw.rounded())
    }

    private func select(_ index: Int) {
        let bounded = min(max(index, 0), Self.steps.count - 1)
        guard Self.steps[bounded] != minutes else { return }
        minutes = Self.steps[bounded]
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
    }

    private func draw(in context: inout GraphicsContext, size: CGSize) {
        let selected = selectedIndex
        let dim = isEnabled ? 1.0 : 0.4
        for (index, value) in Self.steps.enumerated() {
            let x = x(of: index, width: size.width)
            let strength = index <= selected ? 1.0 : 0.3
            let color = Color.appAccent.opacity(strength * dim)
            let isMajor = value == 0 || value.isMultiple(of: 60)
            let height = isMajor ? Self.tickHeight : Self.tickHeight * 0.72
            let top = Self.tickTop + (Self.tickHeight - height)
            let tick = Path(roundedRect: CGRect(x: x - 1.5, y: top, width: 3, height: height),
                            cornerRadius: 1.5)
            context.fill(tick, with: .color(color))

            if isMajor {
                let text = Text(value == 0 ? "∞" : "\(value / 60)h")
                    .font(.system(size: 10, weight: index == selected ? .bold : .medium).monospacedDigit())
                    .foregroundColor(color)
                context.draw(text, at: CGPoint(x: x, y: Self.labelHeight / 2), anchor: .center)
            }
        }

        let px = x(of: selected, width: size.width)
        let baseY = Self.tickTop + Self.tickHeight + 3
        var pointer = Path()
        pointer.move(to: CGPoint(x: px, y: baseY))
        pointer.addLine(to: CGPoint(x: px + 5, y: baseY + 7))
        pointer.addLine(to: CGPoint(x: px - 5, y: baseY + 7))
        pointer.closeSubpath()
        context.fill(pointer, with: .color(Color.appAccent.opacity(dim)))
    }

    /// "1h 30m", "45m", "∞".
    static func label(for minutes: Int) -> String {
        guard minutes > 0 else { return "∞" }
        let hours = minutes / 60, rest = minutes % 60
        if hours == 0 { return "\(rest)m" }
        return rest == 0 ? "\(hours)h" : "\(hours)h \(rest)m"
    }
}
