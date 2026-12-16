public struct Document: Sendable {
    public private(set) var items: [any Annotation] = []
    private var redoStack: [any Annotation] = []

    public init() {}

    public var canUndo: Bool { !items.isEmpty }
    public var canRedo: Bool { !redoStack.isEmpty }

    public mutating func add(_ annotation: any Annotation) {
        items.append(annotation)
        redoStack.removeAll()
    }

    public mutating func undo() {
        guard let last = items.popLast() else { return }
        redoStack.append(last)
    }

    public mutating func redo() {
        guard let last = redoStack.popLast() else { return }
        items.append(last)
    }
}
