import SwiftUI
import ToolAPI

struct ToolbarItemIcon: View {
    let model: EditorModel
    let item: ToolbarItem

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .regular))
            if case .group = item {
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Color.white.opacity(0.7))
            }
        }
        .foregroundStyle(Color.white.opacity(0.84))
        .frame(minWidth: 38, minHeight: 36)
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
                EditingBadge(symbol: "minus.circle.fill", tint: Color(white: 0.35)) {
                    model.hideItem(item)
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
            Text("Click − to hide a tool")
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
