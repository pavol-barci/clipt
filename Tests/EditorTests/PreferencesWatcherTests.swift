import CliptCore
import Testing
import ToolAPI
import StandardTools
@testable import Editor

@MainActor
final class SavedPreferences {
    var values: [EditorPreferences] = []
}

@MainActor
@Suite struct PreferencesWatcherTests {
    let registry = try! ToolRegistry([BrushTool(), RectangleTool(), EllipseTool(), CircleTool(), ArrowTool()])

    func model() -> EditorModel {
        EditorModel(tools: registry, pixelsPerPoint: 1, preferences: .defaults)
    }

    @Test func savesWhenAToolIsChosen() async {
        let m = model()
        let saved = SavedPreferences()
        let watcher = PreferencesWatcher(read: { m.preferences }, save: { saved.values.append($0) })
        m.selectTool(ArrowTool.descriptor.id)
        for _ in 0..<20 where saved.values.isEmpty {
            await Task.yield()
        }
        #expect(saved.values.last?.toolID == "arrow")
        watcher.stop()
    }

    @Test func stopsSaving() async {
        let m = model()
        let saved = SavedPreferences()
        let watcher = PreferencesWatcher(read: { m.preferences }, save: { saved.values.append($0) })
        watcher.stop()
        m.selectWidth(5)
        for _ in 0..<20 {
            await Task.yield()
        }
        #expect(saved.values.isEmpty)
    }
}
