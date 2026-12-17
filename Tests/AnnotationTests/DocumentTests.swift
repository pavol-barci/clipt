import CoreGraphics
import Testing
@testable import Annotation

@Suite struct DocumentTests {
    @Test func addUndoRedo() {
        var d = Document()
        d.add(Stroke(points: [.zero], color: .presets[0], width: 1))
        d.add(Stroke(points: [.zero], color: .presets[1], width: 1))
        d.undo()
        #expect(d.items.count == 1 && d.canRedo && d.canUndo)
        d.redo()
        #expect(d.items.count == 2 && !d.canRedo)
    }

    @Test func newStrokeClearsRedo() {
        var d = Document()
        d.add(Stroke(points: [.zero], color: .presets[0], width: 1))
        d.undo()
        d.add(Stroke(points: [.zero], color: .presets[1], width: 1))
        #expect(!d.canRedo && d.items.count == 1)
    }

    @Test func undoOnEmptyIsNoOp() {
        var d = Document()
        d.undo()
        d.redo()
        #expect(d.items.isEmpty && !d.canUndo && !d.canRedo)
    }

    @Test func revisionCountsChanges() {
        var d = Document()
        d.undo()
        d.redo()
        #expect(d.revision == 0)
        d.add(Stroke(points: [.zero], color: .presets[0], width: 1))
        #expect(d.revision == 1)
        d.undo()
        #expect(d.revision == 2)
        d.redo()
        #expect(d.revision == 3)
        d.redo()
        #expect(d.revision == 3)
    }

    @Test func lineWidthUsesScaleAndClamps() {
        #expect(Style(color: .presets[0], widthIndex: 2, pixelsPerPoint: 2).lineWidth == 10)
        #expect(Style(color: .presets[0], widthIndex: 9, pixelsPerPoint: 1).lineWidth == 18)
    }

    @Test func presetsMatchTheMock() {
        #expect(StyleColor.presets.count == 8)
        #expect(StyleColor.presets[0] == StyleColor(red: 229.0 / 255, green: 83.0 / 255, blue: 75.0 / 255))
    }
}
