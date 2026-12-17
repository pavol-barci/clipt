import Foundation
import Testing
@testable import CliptCore

@Suite struct InstallCheckTests {
    let image = MountedVolume(url: URL(fileURLWithPath: "/Volumes/Clipt"), name: "Clipt", imageURL: URL(fileURLWithPath: "/Users/x/Downloads/Clipt-0.11.0.dmg"))

    @Test func cleanUpFromApplications() {
        #expect(InstallCheck.action(bundlePath: "/Applications/Clipt.app", home: "/Users/x", volumes: [image]) == .cleanUp([image]))
    }

    @Test func cleanUpFromUserApplications() {
        #expect(InstallCheck.action(bundlePath: "/Users/x/Applications/Clipt.app", home: "/Users/x", volumes: [image]) == .cleanUp([image]))
    }

    @Test func runningFromTheImageAsksToMove() {
        #expect(InstallCheck.action(bundlePath: "/private/var/folders/hr/abc/T/AppTranslocation/79B5/d/Clipt.app", home: "/Users/x", volumes: [image]) == .moveToApplications)
        #expect(InstallCheck.action(bundlePath: "/Volumes/Clipt/Clipt.app", home: "/Users/x", volumes: []) == .moveToApplications)
        #expect(InstallCheck.action(bundlePath: "/Volumes/Clipt 1/Clipt.app", home: "/Users/x", volumes: []) == .moveToApplications)
    }

    @Test func otherDrivesAreNotTheImage() {
        #expect(InstallCheck.action(bundlePath: "/Volumes/Data/Apps/Clipt.app", home: "/Users/x", volumes: []) == .none)
        #expect(InstallCheck.action(bundlePath: "/Volumes/Clipter/Clipt.app", home: "/Users/x", volumes: []) == .none)
    }

    @Test func foreignVolumeIsIgnored() {
        let stick = MountedVolume(url: URL(fileURLWithPath: "/Volumes/Clipt"), name: "Clipt", imageURL: nil)
        let other = MountedVolume(url: URL(fileURLWithPath: "/Volumes/Other"), name: "Other", imageURL: URL(fileURLWithPath: "/Users/x/Downloads/Other.dmg"))
        #expect(InstallCheck.action(bundlePath: "/Applications/Clipt.app", home: "/Users/x", volumes: [stick, other]) == .none)
    }

    @Test func allMatchingVolumesAreCleaned() {
        let second = MountedVolume(url: URL(fileURLWithPath: "/Volumes/Clipt 1"), name: "Clipt", imageURL: URL(fileURLWithPath: "/Users/x/Downloads/Clipt-0.10.0.dmg"))
        #expect(InstallCheck.action(bundlePath: "/Applications/Clipt.app", home: "/Users/x", volumes: [image, second]) == .cleanUp([image, second]))
    }

    @Test func elsewhereDoesNothing() {
        #expect(InstallCheck.action(bundlePath: "/Users/x/Desktop/Clipt.app", home: "/Users/x", volumes: [image]) == .none)
        #expect(InstallCheck.action(bundlePath: "/Applications/Clipt.app", home: "/Users/x", volumes: []) == .none)
    }

    @Test func hdiutilInfoMapsMountPoints() throws {
        let info: [String: Any] = ["images": [
            ["image-path": "/Users/x/Downloads/Clipt-0.11.0.dmg", "system-entities": [["dev-entry": "/dev/disk4"], ["dev-entry": "/dev/disk4s1", "mount-point": "/Volumes/Clipt"]]],
            ["image-path": "/Users/x/Other.dmg", "system-entities": [["dev-entry": "/dev/disk5"]]],
        ]]
        let data = try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
        #expect(InstallCheck.imagePaths(hdiutilInfo: data) == ["/Volumes/Clipt": URL(fileURLWithPath: "/Users/x/Downloads/Clipt-0.11.0.dmg")])
        #expect(InstallCheck.imagePaths(hdiutilInfo: Data("nonsense".utf8)).isEmpty)
    }
}
