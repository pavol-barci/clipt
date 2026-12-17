import SwiftUI
import ToolAPI

struct ToolbarView: View {
    let model: EditorModel

    var body: some View {
        let model = model
        HStack(spacing: 2) {
            if model.isEditingToolbar {
                EditingToolbarContent(model: model)
            } else {
                normalContent
            }
        }
        .coordinateSpace(.named(EditingToolbarContent.space))
        .animation(.spring(duration: 0.25), value: model.layout)
        .padding(.leading, 18)
        .padding(.trailing, 14)
        .frame(maxWidth: .infinity, minHeight: 64, maxHeight: 64)
        .background(Color.clear.contentShape(Rectangle()).gesture(WindowDragGesture(), including: model.isEditingToolbar ? .none : .all))
        .contentShape(Rectangle())
        .contextMenu {
            if !model.isEditingToolbar {
                Button("Edit Toolbar…") {
                    model.beginEditingToolbar()
                }
            }
        }
        .environment(\.colorScheme, .dark)
    }

    @ViewBuilder
    private var normalContent: some View {
        let model = model
        Button {
            model.fromToolbar { model.onCommand?(.close) }
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color(white: 0.12).opacity(0.9))
                .frame(width: 26, height: 26)
                .background(Circle().fill(Color(white: 0.92).opacity(model.hovered == ToolbarTip.close.id ? 0.96 : 0.78)))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .toolbarTip(model, .close)
        .padding(.trailing, 12)

        ForEach(model.toolbarItems, id: \.self) { item in
            ToolbarItemView(model: model, item: item)
        }
        if !model.hiddenItems.isEmpty {
            OverflowButton(model: model)
        }
        SelectTextButton(model: model)

        ToolbarSeparator()

        WidthButton(model: model)
        ColorControl(model: model)

        ToolbarSeparator()

        ToolbarIconButton(model: model, tip: .undo, symbol: "arrow.uturn.backward", isOn: false, isEnabled: model.canUndo) {
            model.fromToolbar { model.onCommand?(.undo) }
        }
        ToolbarIconButton(model: model, tip: .redo, symbol: "arrow.uturn.forward", isOn: false, isEnabled: model.canRedo) {
            model.fromToolbar { model.onCommand?(.redo) }
        }

        Spacer(minLength: 12)

        ToolbarIconButton(model: model, tip: .share, symbol: "square.and.arrow.up", isOn: false, isEnabled: true) {
            model.fromToolbar { model.onCommand?(.share) }
        }
        .background(ShareAnchorView(model: model))
        ToolbarIconButton(model: model, tip: .save, symbol: "square.and.arrow.down", isOn: false, isEnabled: true) {
            model.fromToolbar { model.onCommand?(.save) }
        }
        .padding(.trailing, 6)

        Button {
            guard model.acceptsToolbarCopy else { return }
            model.fromToolbar { model.onCommand?(.copy) }
        } label: {
            Text("Copy")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .frame(height: 30)
                .background(Capsule().fill(Color.accentColor))
                .overlay(Capsule().fill(Color.white.opacity(model.hovered == ToolbarTip.copy.id ? 0.14 : 0)))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .toolbarTip(model, .copy)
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
                ToolbarIconButton(model: model, tip: .tool(descriptor), symbol: descriptor.symbol, isOn: model.currentTool == id && !model.isSelectingText, isEnabled: true) {
                    model.fromToolbar { model.selectTool(id) }
                }
            }
        case .group(let group):
            GroupButton(model: model, group: group)
        default:
            EmptyView()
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

extension View {
    func toolbarTip(_ model: EditorModel, _ tip: ToolbarTip) -> some View {
        onHover { inside in
            if inside {
                model.hoverBegan(tip)
            } else {
                model.hoverEnded(tip.id)
            }
        }
    }

    func rowHover(_ model: EditorModel, _ id: String) -> some View {
        onHover { inside in
            model.hoverRow(id, inside: inside)
        }
    }
}

enum Highlight {
    static func opacity(on: Bool, hovered: Bool) -> Double {
        (on ? 0.1 : 0) + (hovered ? 0.07 : 0)
    }
}

struct ToolbarIconButton: View {
    let model: EditorModel
    let tip: ToolbarTip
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
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(Highlight.opacity(on: isOn, hovered: isEnabled && model.hovered == tip.id))))
                .contentShape(Rectangle())
        }
        .buttonStyle(ToolbarPressStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.3)
        .toolbarTip(model, tip)
    }
}

struct ToolbarPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(configuration.isPressed ? 0.14 : 0)))
    }
}
