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
                .font(.system(size: 11))
                .foregroundStyle(Color.white.opacity(0.6))
                .frame(width: 56, height: 24)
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
            HStack(spacing: 6) {
                Capsule()
                    .frame(width: 20, height: WidthButton.thickness(model.style.widthIndex, cap: 10))
                    .frame(width: 22)
                ChevronMark()
            }
            .padding(.horizontal, 8)
        case .colour:
            HStack(spacing: 8) {
                ColorReadout(color: model.style.color, textOpacity: 0.9)
                ChevronMark()
            }
            .padding(.horizontal, 4)
        case .pointerColour:
            HStack(spacing: 4) {
                ColorReadout(color: nil, textOpacity: 0.7)
                Keycap(text: "Tab")
            }
            .padding(.horizontal, 4)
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
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .frame(height: 30)
                .background(Capsule().fill(Color.accentColor.opacity(0.7)))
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

        ToolbarSeparator()

        Text("Hidden")
            .font(.system(size: 11))
            .foregroundStyle(Color.white.opacity(0.5))
            .padding(.trailing, 6)

        if model.hiddenItems.isEmpty {
            Text("Click − to hide an item")
                .font(.system(size: 12))
                .foregroundStyle(Color.white.opacity(0.6))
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
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .frame(height: 30)
                .background(Capsule().fill(Color.accentColor))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct OverflowButton: View {
    let model: EditorModel

    var body: some View {
        let model = model
        MenuChevron(model: model, tip: .overflow, isOpen: model.openMenu == .overflow || model.isCurrentHidden, isActive: model.isCurrentHidden) {
            model.fromToolbar { model.toggle(.overflow) }
        }
        .popover(isPresented: model.isOpen(.overflow), arrowEdge: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                ForEach(model.overflowEntries, id: \.self) { entry in
                    switch entry {
                    case .header(let group):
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
                    }
                }
            }
            .padding(6)
            .frame(width: 220)
            .environment(\.colorScheme, .dark)
        }
    }
}
