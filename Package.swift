// swift-tools-version:6.2
import PackageDescription

let package = Package(
    name: "Clipt",
    platforms: [.macOS(.v26)],
    products: [
        .executable(name: "Clipt", targets: ["Clipt"])
    ],
    targets: [
        .target(name: "CliptCore"),
        .target(name: "Imaging", dependencies: ["CliptCore"]),
        .target(name: "CaptureAPI", dependencies: ["Imaging", "CliptCore"]),
        .target(name: "CarbonHotkey", dependencies: ["CaptureAPI", "CliptCore"]),
        .target(name: "ScreenCaptureKitCapture", dependencies: ["CaptureAPI", "Imaging", "CliptCore"]),
        .target(name: "Overlay", dependencies: ["Imaging", "CliptCore"]),
        .target(name: "Annotation", dependencies: ["Imaging"]),
        .target(name: "ToolAPI", dependencies: ["Annotation", "CliptCore"]),
        .target(name: "StandardTools", dependencies: ["ToolAPI", "Annotation", "Imaging"]),
        .target(name: "ActionAPI", dependencies: ["Imaging"]),
        .target(name: "Output", dependencies: ["ActionAPI", "Imaging", "CliptCore"]),
        .target(name: "Editor", dependencies: ["ToolAPI", "ActionAPI", "Annotation", "Imaging", "CliptCore"]),
        .target(name: "PreviewAPI", dependencies: ["CliptCore"]),
        .target(name: "NotchPreview", dependencies: ["PreviewAPI", "CliptCore"]),
        .target(name: "SettingsWindow", dependencies: ["CliptCore"]),
        .executableTarget(
            name: "Clipt",
            dependencies: ["CliptCore", "Imaging", "CaptureAPI", "CarbonHotkey", "ScreenCaptureKitCapture", "Overlay", "Output", "PreviewAPI", "NotchPreview", "Annotation", "ToolAPI", "StandardTools", "ActionAPI", "Editor", "SettingsWindow"]
        ),
        .testTarget(name: "CliptCoreTests", dependencies: ["CliptCore"]),
        .testTarget(name: "ImagingTests", dependencies: ["Imaging", "CliptCore"]),
        .testTarget(name: "CarbonHotkeyTests", dependencies: ["CarbonHotkey", "CaptureAPI", "CliptCore"]),
        .testTarget(name: "OverlayTests", dependencies: ["Overlay"]),
        .testTarget(name: "OutputTests", dependencies: ["Output", "ActionAPI", "Imaging"]),
        .testTarget(name: "AnnotationTests", dependencies: ["Annotation", "Imaging"]),
        .testTarget(name: "ToolsTests", dependencies: ["StandardTools", "ToolAPI", "Annotation"]),
        .testTarget(name: "EditorTests", dependencies: ["Editor", "ActionAPI", "CliptCore", "StandardTools", "ToolAPI", "Annotation"]),
        .testTarget(name: "PreviewAPITests", dependencies: ["PreviewAPI"]),
        .testTarget(name: "NotchPreviewTests", dependencies: ["NotchPreview", "PreviewAPI"]),
        .testTarget(name: "SettingsWindowTests", dependencies: ["SettingsWindow", "CliptCore"]),
    ]
)
