import Testing
@testable import CliptCore

@Suite struct RelaunchTests {
    @Test func previousPIDRoundTrips() {
        let arguments = ["/Applications/Clipt.app/Contents/MacOS/Clipt"] + Relaunch.arguments(replacing: 4242)
        #expect(Relaunch.previousPID(in: arguments) == 4242)
    }

    @Test func noFlagNoPID() {
        #expect(Relaunch.previousPID(in: ["Clipt"]) == nil)
        #expect(Relaunch.previousPID(in: ["Clipt", Relaunch.flag]) == nil)
        #expect(Relaunch.previousPID(in: ["Clipt", Relaunch.flag, "x"]) == nil)
    }
}
