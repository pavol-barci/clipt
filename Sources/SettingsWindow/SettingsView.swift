import CliptCore
import SwiftUI

struct SettingsView: View {
    let model: SettingsModel
    let onClose: @MainActor () -> Void

    var body: some View {
        let model = model
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color(white: 0.12).opacity(0.9))
                        .frame(width: 26, height: 26)
                        .background(Circle().fill(Color(white: 0.92).opacity(0.85)))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                Text("Clipt Settings")
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
            }
            .padding(.horizontal, 18)
            .frame(height: 60)

            SettingsSection(title: "General") {
                SettingsRow {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Capture shortcut")
                        SettingsHelp(text: "Must include ⌘, ⌃ or ⌥. Shortcuts macOS already uses, like ⌘⇧4, never reach Clipt: turn them off in System Settings → Keyboard → Keyboard Shortcuts first.")
                    }
                } trailing: {
                    VStack(alignment: .trailing, spacing: 4) {
                        ShortcutButton(model: model)
                        Text(model.shortcutError ?? " ")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color.red.opacity(0.9))
                            .lineLimit(1)
                    }
                    .frame(width: 180, alignment: .trailing)
                }
                SettingsDivider()
                SettingsRow {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Launch at login")
                        if model.loginStatus == .requiresApproval {
                            HStack(spacing: 6) {
                                SettingsHelp(text: "Allow Clipt in System Settings → Login Items.")
                                Button("Open") { model.openLoginItems() }
                                    .controlSize(.small)
                            }
                        }
                        if model.loginFailed {
                            SettingsHelp(text: "Couldn't change it.")
                        }
                    }
                } trailing: {
                    Toggle("", isOn: Binding(get: { model.loginStatus == .enabled || model.loginStatus == .requiresApproval }, set: { model.setLaunchAtLogin($0) }))
                        .toggleStyle(.switch)
                        .labelsHidden()
                }
            }

            SettingsSection(title: "Selection") {
                SettingsRow {
                    Text("Background")
                } trailing: {
                    Picker("", selection: Binding(get: { model.settings.background }, set: { model.setBackground($0) })) {
                        Text("Frosted").tag(SelectionBackground.frosted)
                        Text("Dimmed").tag(SelectionBackground.dimmed)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .frame(width: 180)
                }
                SettingsDivider()
                SettingsRow {
                    Text("Frost")
                } trailing: {
                    SettingsSlider(value: model.settings.frost, range: AppSettings.frostRange, suffix: "") { model.setFrost($0) }
                }
                .disabled(model.settings.background == .dimmed)
                .opacity(model.settings.background == .dimmed ? 0.4 : 1)
            }

            SettingsSection(title: "Preview") {
                SettingsRow {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Shows for")
                        SettingsHelp(text: "Hover the preview to keep it. It is copied to the clipboard either way.")
                    }
                } trailing: {
                    SettingsSlider(value: model.settings.previewSeconds, range: AppSettings.previewRange, suffix: " s") { model.setPreviewSeconds($0) }
                }
            }

            SettingsSection(title: "Editor") {
                SettingsRow {
                    Text("Esc closes the window and")
                } trailing: {
                    Picker("", selection: Binding(get: { model.settings.escapeAction }, set: { model.setEscapeAction($0) })) {
                        Text("Discards changes").tag(EscapeAction.discard)
                        Text("Copies the edits").tag(EscapeAction.copy)
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                    .fixedSize()
                }
            }

            SettingsSection(title: "Menu bar") {
                SettingsRow {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Show menu bar icon")
                        SettingsHelp(text: "When it's off, open Clipt again from Applications or Spotlight to bring it back.")
                    }
                } trailing: {
                    Toggle("", isOn: Binding(get: { model.settings.showMenuBarIcon }, set: { model.setShowMenuBarIcon($0) }))
                        .toggleStyle(.switch)
                        .labelsHidden()
                }
            }

            HStack(spacing: 8) {
                Text(model.footer)
                if !model.screenRecordingAllowed {
                    Button("Open System Settings") { model.openScreenRecordingSettings() }
                        .controlSize(.small)
                }
            }
            .font(.system(size: 11.5))
            .foregroundStyle(Color.white.opacity(0.5))
            .padding(.horizontal, 22)
            .padding(.top, 14)
            .padding(.bottom, 18)
        }
        .font(.system(size: 13))
        .foregroundStyle(Color.white.opacity(0.92))
        .frame(width: SettingsWindowController.width, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .environment(\.colorScheme, .dark)
    }
}

struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .kerning(0.4)
                .foregroundStyle(Color.white.opacity(0.45))
                .padding(.horizontal, 22)
                .padding(.top, 14)
            VStack(spacing: 0) {
                content
            }
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.white.opacity(0.06)))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Color.white.opacity(0.1), lineWidth: 0.5))
            .padding(.horizontal, 14)
        }
    }
}

struct SettingsRow<Leading: View, Trailing: View>: View {
    @ViewBuilder let leading: Leading
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: 12) {
            leading
                .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .frame(minHeight: 46)
    }
}

struct SettingsDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.white.opacity(0.08))
            .frame(height: 0.5)
    }
}

struct SettingsHelp: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 11.5))
            .foregroundStyle(Color.white.opacity(0.5))
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct SettingsSlider: View {
    let value: Int
    let range: ClosedRange<Int>
    let suffix: String
    let onChange: @MainActor (Int) -> Void

    var body: some View {
        let onChange = onChange
        HStack(spacing: 10) {
            Slider(value: Binding(get: { Double(value) }, set: { onChange(Int($0.rounded())) }), in: Double(range.lowerBound)...Double(range.upperBound), step: 1)
                .frame(width: 150)
            Text("\(value)\(suffix)")
                .monospacedDigit()
                .frame(width: 34, alignment: .trailing)
        }
    }
}

struct ShortcutButton: View {
    let model: SettingsModel

    var body: some View {
        let model = model
        Button {
            model.beginRecording()
        } label: {
            Text(model.isRecording ? "Press keys…" : model.settings.shortcut.displayString)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(model.isRecording ? Color.accentColor : Color.white.opacity(0.92))
                .padding(.horizontal, 12)
                .frame(minWidth: 96, minHeight: 28)
                .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color.white.opacity(model.isRecording ? 0.14 : 0.08)))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(model.isRecording ? Color.accentColor : Color.white.opacity(0.14), lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
