import AppKit
import Testing
@testable import Glazier

@MainActor
struct GlassPanelTests {
    @Test(arguments: [true, false])
    func onlyShowsOnEveryDesktopWhenAsked(joinsAllSpaces: Bool) {
        let panel = GlassPanel(frame: CGRect(x: 0, y: 0, width: 500, height: 400), joinsAllSpaces: joinsAllSpaces)
        #expect(panel.collectionBehavior.contains(.canJoinAllSpaces) == joinsAllSpaces)
    }
}
