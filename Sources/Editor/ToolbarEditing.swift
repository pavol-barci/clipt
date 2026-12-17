import SwiftUI
import ToolAPI

struct ToolbarItemIcon: View {
    let model: EditorModel
    let item: ToolbarItem

    var body: some View {
        content
            .foregroundStyle(Color.white.opacity(0.84))
            .frame(minHeight: 36)
    }

    @ViewBuilder
    private var content: some View {
        let model = model
        switch item {
        case .tool, .group:
            HStack(spacing: 3) {
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .regular))
                if case .group = item {
                    ChevronMark()
                }
            }
            .frame(minWidth: 38)
        case .control(let control):
            ControlPreview(model: model, control: control)
        case .divider:
            Rectangle()
                .fill(Color.white.opacity(0.4))
                .frame(width: 2, height: 24)
                .frame(width: 14)
        case .space:
            Text("Space")
                .font(.system(size: 10))
                .fixedSize()
                .foregroundStyle(Color.white.opacity(0.6))
                .frame(width: 46, height: 24)
                .overlay(Capsule().stroke(Color.white.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [3, 3])))
        }
    }

    private var symbol: String {
        switch item {
        case .tool(let id):
            model.descriptor(id)?.symbol ?? "questionmark"
        case .group(let group):
            model.lastTool(in: group)?.symbol ?? model.tools(in: group).first?.symbol ?? "questionmark"
        default:
            "questionmark"
        }
    }
}

struct ChevronMark: View {
    var body: some View {
        Image(systemName: "chevron.down")
            .font(.system(size: 9, weight: .bold))
            .foregroundStyle(Color.white.opacity(0.7))
    }
}

struct ControlPreview: View {
    let model: EditorModel
    let control: ToolbarControl

    var body: some View {
        switch control {
        case .selectText:
            icon("text.viewfinder")
        case .width:
            Capsule()
                .frame(width: 20, height: WidthButton.thickness(model.style.widthIndex, cap: 10))
                .frame(minWidth: 38)
        case .colour:
            Swatch(color: model.style.color, size: 18)
                .frame(minWidth: 38)
        case .pointerColour:
            icon("eyedropper")
        case .undo:
            icon("arrow.uturn.backward")
        case .redo:
            icon("arrow.uturn.forward")
        case .share:
            icon("square.and.arrow.up")
        case .save:
            icon("square.and.arrow.down")
        case .copy:
            Text("Copy")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white)
                .fixedSize()
                .padding(.horizontal, 9)
                .frame(height: 22)
                .background(Capsule().fill(Color.accentColor.opacity(0.7)))
                .frame(minWidth: 38)
        }
    }

    private func icon(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 18, weight: .regular))
            .frame(minWidth: 38)
    }
}

struct EditingBadge: View {
    let symbol: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 14))
                .symbolRenderingMode(.palette)
                .foregroundStyle(Color.white, tint)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .offset(x: -4, y: -4)
    }
}

struct EditableItemView: View {
    let model: EditorModel
    let item: ToolbarItem

    var body: some View {
        let model = model
        let item = item
        let lifted = model.draggingItem == item
        ToolbarItemIcon(model: model, item: item)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(lifted ? 0.12 : 0.05)))
            .scaleEffect(lifted ? 1.08 : 1)
            .contentShape(Rectangle())
            .overlay(alignment: .topLeading) {
                if item.canHide {
                    EditingBadge(symbol: "minus.circle.fill", tint: Color(white: 0.35)) {
                        model.hideItem(item)
                    }
                }
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.frame(in: .named(EditingToolbarContent.space)).midX
            } action: { mid in
                model.itemMids[item] = mid
            }
            .gesture(
                DragGesture(minimumDistance: 3, coordinateSpace: .named(EditingToolbarContent.space))
                    .onChanged { value in
                        model.dragItem(item, toX: value.location.x)
                    }
                    .onEnded { _ in
                        model.endItemDrag()
                    }
            )
            .zIndex(lifted ? 1 : 0)
            .padding(.horizontal, 2)
    }
}

struct HiddenItemView: View {
    let model: EditorModel
    let item: ToolbarItem

    var body: some View {
        let model = model
        let item = item
        Button {
            model.showItem(item)
        } label: {
            ToolbarItemIcon(model: model, item: item)
                .opacity(0.45)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topLeading) {
            EditingBadge(symbol: "plus.circle.fill", tint: Color.accentColor) {
                model.showItem(item)
            }
        }
        .padding(.horizontal, 2)
    }
}

struct EditingToolbarContent: View {
    nonisolated static let space = "toolbar"
    let model: EditorModel

    var body: some View {
        let model = model
        ForEach(model.toolbarItems, id: \.self) { item in
            EditableItemView(model: model, item: item)
        }
        Spacer(minLength: 0)
    }
}

struct EditingTray: View {
    let model: EditorModel

    var body: some View {
        let model = model
        if model.isEditingToolbar {
            HStack(spacing: 2) {
                Text("Hidden")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.white.opacity(0.5))
                    .fixedSize()
                    .padding(.trailing, 8)

                if model.hiddenItems.isEmpty {
                    Text("Click − on an item to hide it")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.white.opacity(0.6))
                        .fixedSize()
                } else {
                    ForEach(model.hiddenItems, id: \.self) { item in
                        HiddenItemView(model: model, item: item)
                    }
                }

                Spacer(minLength: 12)

                Button {
                    model.resetToolbar()
                } label: {
                    Text("Reset to Default")
                        .font(.system(size: 12))
                        .fixedSize()
                        .foregroundStyle(Color.white.opacity(0.8))
                        .padding(.horizontal, 8)
                        .frame(height: 30)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.trailing, 6)

                Button {
                    model.endEditingToolbar()
                } label: {
                    Text("Done")
                        .font(.system(size: 13, weight: .semibold))
                        .fixedSize()
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .frame(height: 30)
                        .background(Capsule().fill(Color.accentColor))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(.leading, 14)
            .padding(.trailing, 10)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color(white: 0.2).opacity(0.94)))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5))
            .environment(\.colorScheme, .dark)
        }
    }
}

struct OverflowButton: View {
    static let maxHeight: CGFloat = 440
    let model: EditorModel

    var body: some View {
        let model = model
        let isOpen = model.openMenu == .overflow
        Button {
            model.fromToolbar { model.toggle(.overflow) }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(model.isCurrentHidden ? Highlight.selectedIcon : Color.white.opacity(0.84))
                .frame(minWidth: 38, minHeight: 36)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Highlight.tile(selected: model.isCurrentHidden, open: isOpen, hovered: model.hovered == ToolbarTip.overflow.id)))
                .contentShape(Rectangle())
        }
        .buttonStyle(ToolbarPressStyle())
        .toolbarTip(model, .overflow)
        .background {
            if model.hiddenItems.contains(.control(.share)) {
                ShareAnchorView(model: model)
            }
        }
        .popover(isPresented: model.isOpen(.overflow), arrowEdge: .bottom) {
            let hasCustom = model.customColor != nil
            let columns = OverflowColumns.split(model.overflowEntries, limit: Self.maxHeight) { entry, first in
                OverflowColumns.height(entry, isFirst: first, hasCustomColour: hasCustom)
            }
            HStack(alignment: .top, spacing: 0) {
                ForEach(Array(columns.enumerated()), id: \.offset) { index, column in
                    if index > 0 {
                        Rectangle()
                            .fill(Color.white.opacity(0.1))
                            .frame(width: 1)
                            .padding(.vertical, 10)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(Array(column.enumerated()), id: \.element) { offset, entry in
                            OverflowEntryView(model: model, entry: entry, isFirst: offset == 0)
                        }
                    }
                    .padding(MenuMetrics.padding)
                    .frame(width: 220, alignment: .top)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .focusEffectDisabled()
            .environment(\.colorScheme, .dark)
        }
    }
}

struct OverflowEntryView: View {
    let model: EditorModel
    let entry: OverflowEntry
    let isFirst: Bool

    var body: some View {
        let model = model
        switch entry {
        case .section(let section):
            if !isFirst {
                Divider()
                    .padding(.vertical, 4)
            }
            Text(section.title.uppercased())
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.45))
                .padding(.horizontal, 10)
                .padding(.top, 2)
        case .groupHeader(let group):
            Text(GroupButton.title(group))
                .font(.system(size: 11))
                .foregroundStyle(Color.white.opacity(0.5))
                .padding(.horizontal, 10)
                .padding(.top, 6)
        case .tool(let id):
            if let descriptor = model.descriptor(id) {
                MenuRow(model: model, id: "row.overflow.\(id.rawValue)", isOn: model.currentTool == id) {
                    model.fromToolbar {
                        model.selectTool(id)
                        model.openMenu = nil
                    }
                } label: {
                    Image(systemName: descriptor.symbol)
                        .font(.system(size: 15))
                        .frame(width: 22)
                    Text(descriptor.name)
                        .font(.system(size: 13))
                    Spacer(minLength: 8)
                    Keycap(text: descriptor.key.uppercased())
                }
            }
        case .control(let control):
            OverflowControlRow(model: model, control: control)
        }
    }
}

struct OverflowControlRow: View {
    let model: EditorModel
    let control: ToolbarControl

    var body: some View {
        let model = model
        switch control {
        case .selectText:
            MenuRow(model: model, id: "row.overflow.selectText", isOn: model.isSelectingText) {
                model.fromToolbar {
                    model.openMenu = nil
                    model.toggleSelectText()
                }
            } label: {
                label(symbol: "text.viewfinder", title: "Select Text", keys: "⌥")
            }
        case .width:
            WidthRows(model: model)
        case .colour:
            ColorMenu(model: model, inset: 10)
        case .pointerColour:
            HStack(spacing: 10) {
                ColorReadout(color: model.hoverColor, textOpacity: 0.7)
                Text("Pointer colour")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.white.opacity(0.7))
                Spacer(minLength: 8)
                Keycap(text: "Tab")
            }
            .padding(.horizontal, 10)
            .frame(minHeight: 30)
        case .undo:
            command(.undo, symbol: "arrow.uturn.backward", title: "Undo", keys: "⌘Z", enabled: model.canUndo)
        case .redo:
            command(.redo, symbol: "arrow.uturn.forward", title: "Redo", keys: "⇧⌘Z", enabled: model.canRedo)
        case .share:
            command(.share, symbol: "square.and.arrow.up", title: "Share…", keys: nil, enabled: true)
        case .save:
            command(.save, symbol: "square.and.arrow.down", title: "Save…", keys: "⌘S", enabled: true)
        case .copy:
            command(.copy, symbol: "doc.on.doc", title: "Copy", keys: "⌘C", enabled: true)
        }
    }

    private func command(_ command: EditorCommand, symbol: String, title: String, keys: String?, enabled: Bool) -> some View {
        let model = model
        return MenuRow(model: model, id: "row.overflow.\(control.rawValue)", isOn: false) {
            guard enabled, command != .copy || model.acceptsToolbarCopy else { return }
            model.fromToolbar {
                model.openMenu = nil
                model.onCommand?(command)
            }
        } label: {
            label(symbol: symbol, title: title, keys: keys)
        }
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.4)
    }

    @ViewBuilder
    private func label(symbol: String, title: String, keys: String?) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 15))
            .frame(width: 22)
        Text(title)
            .font(.system(size: 13))
        Spacer(minLength: 8)
        if let keys {
            Keycap(text: keys)
        }
    }
}
