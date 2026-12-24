import CoreGraphics
import Testing
@testable import Glazier

struct DisplayPlacementTests {
    let mac = Display(id: 1, visibleFrame: CGRect(x: 0, y: 0, width: 1600, height: 1000))
    let iPad = Display(id: 2, visibleFrame: CGRect(x: 1600, y: 200, width: 800, height: 500))

    @Test func keepsItsRelativePlaceAndSizeOnASmallerDisplay() {
        let placement = DisplayPlacement(frame: CGRect(x: 400, y: 100, width: 1000, height: 800), on: mac)
        #expect(placement.frame(on: iPad) == CGRect(x: 1800, y: 250, width: 500, height: 400))
    }

    @Test func returnsToTheSameFrameOnTheSameDisplay() {
        let frame = CGRect(x: 400, y: 100, width: 1000, height: 800)
        #expect(DisplayPlacement(frame: frame, on: mac).frame(on: mac) == frame)
    }

    @Test func staysInsideTheDisplayWhenItWasPartlyOutside() {
        let placement = DisplayPlacement(frame: CGRect(x: -300, y: 700, width: 1000, height: 800), on: mac)
        #expect(mac.visibleFrame.contains(placement.frame(on: mac)))
    }

    @Test func neverShrinksBelowAUsableSize() {
        let placement = DisplayPlacement(frame: CGRect(x: 0, y: 0, width: 400, height: 300), on: mac)
        #expect(placement.frame(on: iPad).size == DisplayPlacement.minimumSize)
    }

    @Test func nextDisplayWrapsRound() {
        #expect(Display.next(after: 1, in: [mac, iPad]) == iPad)
        #expect(Display.next(after: 2, in: [mac, iPad]) == mac)
    }

    @Test func nextDisplayFallsBackToTheFirstWhenTheCurrentOneIsGone() {
        #expect(Display.next(after: 99, in: [mac, iPad]) == mac)
        #expect(Display.next(after: 99, in: []) == nil)
    }
}
