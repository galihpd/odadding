// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

struct DeviceScrollSettings: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var permissions = Permissions.shared
    @ObservedObject private var service = DeviceScrollDirectionService.shared
    @ObservedObject private var monitor = PointingDeviceMonitor.shared
    @AppStorage(DefaultsKey.deviceScrollDirectionEnabled) private var enabled = false

    private var text: DeviceScrollStrings { FeatureStrings.deviceScroll(l10n.language) }

    var body: some View {
        Form {
            Section(text.name) {
                Toggle(text.enable, isOn: $enabled)
                    .onChange(of: enabled) { _, value in
                        service.syncWithPreferences()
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
                if enabled, service.isRunning {
                    Label(text.activeNow, systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
                Text(text.globalInvertNote)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section(text.devicesTitle) {
                if monitor.devices.isEmpty {
                    Text(text.noDevices).foregroundStyle(.secondary)
                } else {
                    ForEach(monitor.devices) { device in
                        HStack(spacing: 10) {
                            Image(systemName: device.kind == .trackpad ? "rectangle.and.hand.point.up.left" : "computermouse")
                                .frame(width: 22)
                                .foregroundStyle(Color.appAccent)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(device.name)
                                Text(device.kind == .trackpad ? text.trackpad : text.mouse)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Picker(device.name, selection: binding(for: device)) {
                                ForEach(DeviceScrollDirection.allCases) { value in
                                    Text(text.direction(value)).tag(value)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .frame(width: 150)
                            .disabled(!enabled)
                        }
                    }
                }
                Text(text.devicesCaption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(String(format: text.systemNow,
                            DeviceScrollDirectionService.systemNaturalScrolling ? text.natural : text.standard))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .onAppear { service.syncWithPreferences() }
    }

    private func binding(for device: PointingDevice) -> Binding<DeviceScrollDirection> {
        Binding(get: { service.direction(for: device.id) },
                set: { service.setDirection($0, for: device.id) })
    }
}
