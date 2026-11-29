// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

struct KeyboardHapticsSettings: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var permissions = Permissions.shared
    @ObservedObject private var haptics = KeyboardHapticsService.shared
    @AppStorage(DefaultsKey.keyboardHapticsEnabled) private var enabled = false
    @AppStorage(DefaultsKey.keyboardHapticsStrength) private var strengthRaw = KeyboardHapticsStrength.fallback.rawValue
    @AppStorage(DefaultsKey.keyboardHapticsMode) private var modeRaw = KeyboardHapticsMode.fallback.rawValue

    private var text: KeyboardHapticsStrings { FeatureStrings.keyboardHaptics(l10n.language) }

    private var strength: Binding<KeyboardHapticsStrength> {
        Binding(get: { KeyboardHapticsStrength.sanitized(strengthRaw) },
                set: { strengthRaw = $0.rawValue; haptics.preview($0); haptics.syncWithPreferences() })
    }

    private var mode: Binding<KeyboardHapticsMode> {
        Binding(get: { KeyboardHapticsMode.sanitized(modeRaw) },
                set: { modeRaw = $0.rawValue; haptics.syncWithPreferences() })
    }

    var body: some View {
        Form {
            Section(text.name) {
                Toggle(text.enable, isOn: $enabled)
                    .onChange(of: enabled) { _, value in
                        haptics.syncWithPreferences()
                        guard value, !permissions.accessibility else { return }
                        permissions.requestAccessibility()
                        permissions.openAccessibilitySettings()
                    }
                Text(text.caption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if enabled, !permissions.accessibility {
                    PermissionRow(kind: .accessibility)
                }
                if enabled, haptics.isRunning {
                    Label(text.activeNow, systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }

            Section(text.strengthLabel) {
                HStack {
                    Picker(text.strengthLabel, selection: strength) {
                        ForEach(KeyboardHapticsStrength.allCases) { value in
                            Text(text.strength(value)).tag(value)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    Button(text.tryButton) { haptics.preview(strength.wrappedValue) }
                }
                if !haptics.usesPreciseActuator {
                    Text(text.fallbackNote)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section(text.modeLabel) {
                Picker(text.modeLabel, selection: mode) {
                    ForEach(KeyboardHapticsMode.allCases) { value in
                        Text(text.mode(value)).tag(value)
                    }
                }
                .pickerStyle(.radioGroup)
                .labelsHidden()
                Text(text.modeCaption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .onAppear {
            strengthRaw = KeyboardHapticsStrength.sanitized(strengthRaw).rawValue
            modeRaw = KeyboardHapticsMode.sanitized(modeRaw).rawValue
        }
    }
}
