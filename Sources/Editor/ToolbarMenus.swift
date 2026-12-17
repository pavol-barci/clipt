import AppKit
import Annotation
import SwiftUI
import ToolAPI

extension StyleColor {
    var swiftUIColor: Color {
        Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

extension EditorModel {
    func isOpen(_ menu: ToolbarMenu) -> Binding<Bool> {
        let model = self
        return Binding(
            get: { MainActor.assumeIsolated { model.openMenu == menu } },
            set: { open in
                MainActor.assumeIsolated {
                    if open {
                        model.openMenu = menu
                    } else {
                        model.menuDismissed(menu)
                    }
                }
            }
        )
    }
}

struct MenuChevron: View {
    let model: EditorModel
    let tip: ToolbarTip
    let isOpen: Bool
    var isPlain = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.down")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(Color.white.opacity(model.hovered == tip.id || isOpen ? 0.95 : 0.7))
                .frame(width: 16, height: 36)
                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color.white.opacity(isPlain ? 0 : Highlight.opacity(on: isOpen, hovered: model.hovered == tip.id))))
                .contentShape(Rectangle())
        }
        .buttonStyle(ToolbarPressStyle())
        .toolbarTip(model, tip)
    }
}

struct Keycap: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .medium))
            .foregroundStyle(Color.white.opacity(0.5))
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 5)
            .frame(minWidth: 18, minHeight: 16)
            .background(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Color.white.opacity(0.3), lineWidth: 1))
    }
}

struct Swatch: View {
    let color: StyleColor
    let size: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
            .fill(color.swiftUIColor)
            .frame(width: size, height: size)
            .overlay(RoundedRectangle(cornerRadius: size * 0.3, style: .continuous).stroke(Color.white.opacity(0.9), lineWidth: 1.5))
    }
}

enum MenuMetrics {
    static let popoverCornerRadius: CGFloat = 19
    static let padding: CGFloat = 6
    static let rowCornerRadius = popoverCornerRadius - padding
}

struct MenuRow<Label: View>: View {
    let model: EditorModel
    let id: String
    let isOn: Bool
    let action: () -> Void
    @ViewBuilder let label: () -> Label

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) { label() }
                .foregroundStyle(isOn ? Color.accentColor : Color.white.opacity(0.9))
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, minHeight: 30, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: MenuMetrics.rowCornerRadius, style: .continuous).fill(Color.white.opacity(Highlight.opacity(on: isOn, hovered: model.hovered == id))))
                .contentShape(Rectangle())
        }
        .buttonStyle(ToolbarPressStyle(cornerRadius: MenuMetrics.rowCornerRadius))
        .rowHover(model, id)
    }
}

struct GroupButton: View {
    let model: EditorModel
    let group: ToolGroup

    static func title(_ group: ToolGroup) -> String {
        switch group {
        case .shapes: "Shapes"
        case .hide: "Hide content"
        }
    }

    var body: some View {
        let model = model
        let group = group
        let last = model.lastTool(in: group)
        let isOn = model.isCurrent(group) && !model.isSelectingText
        let isOpen = model.openMenu == .group(group)
        let hovered = model.hovered == ToolbarTip.group(group).id || last.map { model.hovered == ToolbarTip.tool($0).id } == true
        HStack(spacing: 0) {
            if let last {
                ToolbarIconButton(model: model, tip: .tool(last), symbol: last.symbol, isOn: isOn, isEnabled: true, isPlain: true) {
                    model.fromToolbar { model.selectTool(last.id) }
                }
            }
            MenuChevron(model: model, tip: .group(group), isOpen: isOpen, isPlain: true) {
                model.fromToolbar { model.toggle(.group(group)) }
            }
            .popover(isPresented: model.isOpen(.group(group)), arrowEdge: .bottom) {
                VStack(spacing: 2) {
                    ForEach(model.tools(in: group), id: \.id.rawValue) { descriptor in
                        MenuRow(model: model, id: "row.\(descriptor.id.rawValue)", isOn: model.currentTool == descriptor.id) {
                            model.fromToolbar {
                                model.selectTool(descriptor.id)
                                model.openMenu = nil
                            }
                        } label: {
                            Image(systemName: descriptor.symbol)
                                .font(.system(size: 15))
                                .frame(width: 22)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(descriptor.name)
                                    .font(.system(size: 13))
                                if let note = descriptor.note {
                                    Text(note)
                                        .font(.system(size: 11))
                                        .foregroundStyle(Color.white.opacity(0.55))
                                }
                            }
                            .padding(.vertical, 4)
                            Spacer(minLength: 8)
                            Keycap(text: descriptor.key.uppercased())
                        }
                    }
                }
                .padding(MenuMetrics.padding)
                .frame(width: 250)
                .focusEffectDisabled()
                .environment(\.colorScheme, .dark)
            }
        }
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(Highlight.opacity(on: isOn || isOpen, hovered: hovered))))
    }
}

struct WidthButton: View {
    let model: EditorModel

    static func thickness(_ index: Int, cap: CGFloat) -> CGFloat {
        min(Style.widths[min(max(index, 0), Style.widths.count - 1)], cap)
    }

    var body: some View {
        let model = model
        Button {
            model.fromToolbar { model.toggle(.width) }
        } label: {
            HStack(spacing: 6) {
                Capsule()
                    .fill(Color.white.opacity(0.84))
                    .frame(width: 20, height: Self.thickness(model.style.widthIndex, cap: 10))
                    .frame(width: 22, height: 36)
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Color.white.opacity(0.7))
            }
            .padding(.horizontal, 8)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(Highlight.opacity(on: model.openMenu == .width, hovered: model.hovered == ToolbarTip.width.id))))
            .contentShape(Rectangle())
        }
        .buttonStyle(ToolbarPressStyle())
        .toolbarTip(model, .width)
        .popover(isPresented: model.isOpen(.width), arrowEdge: .bottom) {
            WidthRows(model: model)
                .padding(MenuMetrics.padding)
                .frame(width: 190)
                .focusEffectDisabled()
                .environment(\.colorScheme, .dark)
        }
    }
}

struct WidthRows: View {
    let model: EditorModel

    var body: some View {
        let model = model
        VStack(spacing: 2) {
            ForEach(Array(Style.widths.indices), id: \.self) { index in
                MenuRow(model: model, id: "row.width.\(index)", isOn: model.style.clampedWidthIndex == index) {
                    model.fromToolbar {
                        model.selectWidth(index)
                        model.openMenu = nil
                    }
                } label: {
                    Capsule()
                        .frame(width: 120, height: WidthButton.thickness(index, cap: 20))
                        .frame(height: 28)
                    Spacer(minLength: 8)
                    Keycap(text: "\(index + 1)")
                }
            }
        }
    }
}

struct ColourControl: View {
    let model: EditorModel

    static func copyHex(_ hex: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(hex, forType: .string)
    }

    var body: some View {
        let model = model
        let current = model.style.color
        let isOpen = model.openMenu == .color
        let hovered = model.hovered == ToolbarTip.hex.id || model.hovered == ToolbarTip.colors.id
        HStack(spacing: 0) {
            Button {
                model.fromToolbar { Self.copyHex(current.hex) }
            } label: {
                ColorReadout(color: current, textOpacity: 0.9)
                    .padding(.horizontal, 6)
                    .frame(height: 36)
                    .contentShape(Rectangle())
            }
            .buttonStyle(ToolbarPressStyle())
            .toolbarTip(model, .hex)

            MenuChevron(model: model, tip: .colors, isOpen: isOpen, isPlain: true) {
                model.fromToolbar { model.toggle(.color) }
            }
            .popover(isPresented: model.isOpen(.color), arrowEdge: .bottom) {
                ColorMenu(model: model)
            }
        }
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(Highlight.opacity(on: isOpen, hovered: hovered))))
    }
}

struct PointerColourView: View {
    let model: EditorModel

    var body: some View {
        HStack(spacing: 4) {
            ColorReadout(color: model.hoverColor, textOpacity: 0.7)
            Keycap(text: "Tab")
                .opacity(model.hoverColor == nil ? 0.4 : 1)
        }
        .padding(.horizontal, 4)
    }
}

struct ColorReadout: View {
    static let swatchSize: CGFloat = 14
    let color: StyleColor?
    let textOpacity: Double

    var body: some View {
        VStack(spacing: 2) {
            if let color {
                Swatch(color: color, size: Self.swatchSize)
            } else {
                RoundedRectangle(cornerRadius: Self.swatchSize * 0.3, style: .continuous)
                    .stroke(Color.white.opacity(0.3), style: StrokeStyle(lineWidth: 1.5, dash: [2, 2]))
                    .frame(width: Self.swatchSize, height: Self.swatchSize)
            }
            Text(color?.hex ?? "#------")
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundStyle(Color.white.opacity(color == nil ? 0.3 : textOpacity))
                .lineLimit(1)
                .fixedSize()
        }
        .frame(width: 48)
    }
}

struct ColorMenu: View {
    let model: EditorModel
    var inset: CGFloat = 12

    var body: some View {
        let model = model
        VStack(alignment: .leading, spacing: 10) {
            Grid(horizontalSpacing: 10, verticalSpacing: 10) {
                ForEach(0..<2, id: \.self) { row in
                    GridRow {
                        ForEach(0..<4, id: \.self) { column in
                            ColorDot(model: model, color: StyleColor.presets[row * 4 + column])
                        }
                    }
                }
            }
            if let custom = model.customColor {
                HStack(spacing: 10) {
                    ColorDot(model: model, color: custom)
                    Text("Custom")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.white.opacity(0.7))
                }
            }
            Button {
                model.fromToolbar {
                    model.openMenu = nil
                    model.onMoreColors?()
                }
            } label: {
                Text("More Colours…")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.white.opacity(0.9))
                    .padding(.horizontal, 10)
                    .frame(maxWidth: .infinity, minHeight: 28, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color.white.opacity(Highlight.opacity(on: false, hovered: model.hovered == "row.more-colours"))))
                    .contentShape(Rectangle())
            }
            .buttonStyle(ToolbarPressStyle())
            .rowHover(model, "row.more-colours")
        }
        .padding(inset)
        .focusEffectDisabled()
        .environment(\.colorScheme, .dark)
    }
}

struct ColorDot: View {
    let model: EditorModel
    let color: StyleColor

    var body: some View {
        let model = model
        let color = color
        let isOn = model.style.color == color
        Button {
            model.fromToolbar {
                model.selectColor(color)
                model.openMenu = nil
            }
        } label: {
            Circle()
                .fill(color.swiftUIColor)
                .frame(width: 28, height: 28)
                .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1))
                .padding(3)
                .overlay(Circle().stroke(isOn ? Color.white : (model.hovered == "row.color.\(color.hex)" ? Color.white.opacity(0.45) : Color.clear), lineWidth: 2))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(color.hex)
        .rowHover(model, "row.color.\(color.hex)")
    }
}
