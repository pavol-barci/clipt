import SwiftUI
import ToolAPI

struct ToolbarView: View {
    let model: EditorModel

    var body: some View {
        let model = model
        HStack(spacing: 2) {
            Button {
                model.fromToolbar { model.onCommand?(.close) }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(white: 0.12).opacity(0.9))
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(Color(white: 0.92).opacity(0.78)))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help("Close and discard (⌘W)")
            .padding(.trailing, 12)

            ForEach(model.toolbarItems, id: \.self) { item in
                ToolbarItemView(model: model, item: item)
            }

            ToolbarSeparator()

            WidthButton(model: model)
            ColorControl(model: model)

            ToolbarSeparator()

            ToolbarIconButton(symbol: "arrow.uturn.backward", isOn: false, isEnabled: model.canUndo) {
                model.fromToolbar { model.onCommand?(.undo) }
            }
            .help("Undo (⌘Z)")
            ToolbarIconButton(symbol: "arrow.uturn.forward", isOn: false, isEnabled: model.canRedo) {
                model.fromToolbar { model.onCommand?(.redo) }
            }
            .help("Redo (⇧⌘Z)")

            Spacer(minLength: 12)

            ToolbarIconButton(symbol: "square.and.arrow.up", isOn: false, isEnabled: true) {
                model.fromToolbar { model.onCommand?(.share) }
            }
            .background(ShareAnchorView(model: model))
            .help("Share")
            ToolbarIconButton(symbol: "square.and.arrow.down", isOn: false, isEnabled: true) {
                model.fromToolbar { model.onCommand?(.save) }
            }
            .help("Save (⌘S)")
            .padding(.trailing, 6)

            Button {
                model.fromToolbar { model.onCommand?(.copy) }
            } label: {
                Text("Copy")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .frame(height: 30)
                    .background(Capsule().fill(Color.accentColor))
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .help("Copy and close (⌘C)")
        }
        .padding(.leading, 18)
        .padding(.trailing, 14)
        .frame(maxWidth: .infinity, minHeight: 64, maxHeight: 64)
        .background(Color.clear.contentShape(Rectangle()).gesture(WindowDragGesture()))
        .environment(\.colorScheme, .dark)
    }
}

struct ToolbarItemView: View {
    let model: EditorModel
    let item: ToolbarItem

    var body: some View {
        let model = model
        switch item {
        case .tool(let id):
            if let descriptor = model.descriptor(id) {
                ToolbarIconButton(symbol: descriptor.symbol, isOn: model.currentTool == id, isEnabled: true) {
                    model.fromToolbar { model.selectTool(id) }
                }
                .help("\(descriptor.name) (\(descriptor.key.uppercased()))")
            }
        case .group(let group):
            GroupButton(model: model, group: group)
        }
    }
}

struct ToolbarSeparator: View {
    var body: some View {
        Rectangle()
            .fill(Color.white.opacity(0.16))
            .frame(width: 1, height: 26)
            .padding(.horizontal, 10)
    }
}

struct ToolbarIconButton: View {
    let symbol: String
    let isOn: Bool
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .regular))
                .foregroundStyle(isOn ? Color.accentColor : Color.white.opacity(0.84))
                .frame(minWidth: 38, minHeight: 36)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(isOn ? 0.1 : 0)))
                .contentShape(Rectangle())
        }
        .buttonStyle(ToolbarPressStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.3)
    }
}

struct ToolbarPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(configuration.isPressed ? 0.14 : 0)))
    }
}
