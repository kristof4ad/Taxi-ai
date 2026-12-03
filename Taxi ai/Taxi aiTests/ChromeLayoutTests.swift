import CoreGraphics
import Testing

@testable import Taxi_ai

struct ChromeLayoutTests {
    @Test(arguments: [20, 47, 59, 62] as [CGFloat])
    func topPaddingFollowsSafeAreaInset(inset: CGFloat) {
        #expect(ChromeLayout.topPadding(safeAreaTop: inset) == inset)
    }

    @Test(arguments: [0, 8] as [CGFloat])
    func topPaddingHasMinimumWhenInsetIsSmall(inset: CGFloat) {
        #expect(ChromeLayout.topPadding(safeAreaTop: inset) == ChromeLayout.minimumTopPadding)
    }

    @Test func menuCardKeepsItsOffsetWhenInsetCoversTheStatusBar() {
        #expect(ChromeLayout.menuCardTopPadding(safeAreaTop: 62) == 62)
        #expect(ChromeLayout.menuCardTopPadding(safeAreaTop: 59) == 62)
    }

    @Test func menuCardMovesDownWithTheButtonWhenThereIsNoInset() {
        #expect(ChromeLayout.menuCardTopPadding(safeAreaTop: 0) == 78)
    }

    @Test func panelLeavesRoomForTheMenuButton() {
        #expect(ChromeLayout.panelTopPadding(safeAreaTop: 0) == 68)
        #expect(ChromeLayout.panelTopPadding(safeAreaTop: 62) == 114)
    }
}
