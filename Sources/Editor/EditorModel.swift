import Annotation
import CoreGraphics
import Observation
import ToolAPI

@MainActor
@Observable
final class EditorModel {
    static let defaultColor = StyleColor.presets[0]
    static let defaultWidthIndex = 2

    let tools: ToolRegistry
    var document = Document()
    var currentTool: ToolID
    var style: Style
    var draft: (any Annotation)?
    @ObservationIgnored var onCommand: (@MainActor (EditorCommand) -> Void)?

    init(tools: ToolRegistry, pixelsPerPoint: CGFloat) {
        self.tools = tools
        currentTool = tools.first.descriptor.id
        style = Style(color: Self.defaultColor, widthIndex: Self.defaultWidthIndex, pixelsPerPoint: pixelsPerPoint)
    }

    var canUndo: Bool { document.canUndo }
    var canRedo: Bool { document.canRedo }

    var activeTool: any Tool {
        tools.tool(for: currentTool) ?? tools.first
    }

    var toolbarTools: [ToolDescriptor] {
        tools.descriptors.filter { $0.group == nil }
    }

    var annotationsToDraw: [any Annotation] {
        draft.map { document.items + [$0] } ?? document.items
    }
}
