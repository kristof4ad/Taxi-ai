import CoreGraphics
import SwiftUI
import Testing

@testable import Taxi_ai

struct MapPanelArrangementTests {
    @Test func compactWidthIsStacked() {
        let geometry = FoldAwareGeometry(size: CGSize(width: 382, height: 678))
        #expect(MapPanelArrangement.make(for: geometry, horizontalSizeClass: .compact) == .stacked)
    }

    @Test func compactWidthStaysStackedEvenWhenWide() {
        let geometry = FoldAwareGeometry(size: CGSize(width: 800, height: 380))
        #expect(MapPanelArrangement.make(for: geometry, horizontalSizeClass: .compact) == .stacked)
    }

    @Test func regularWidthPortraitIsStacked() {
        let geometry = FoldAwareGeometry(size: CGSize(width: 669, height: 900))
        #expect(MapPanelArrangement.make(for: geometry, horizontalSizeClass: .regular) == .stacked)
    }

    @Test func regularWidthLandscapeSplitsAtTheFold() {
        let geometry = FoldAwareGeometry(size: CGSize(width: 867, height: 635), verticalFold: 470...481)
        #expect(
            MapPanelArrangement.make(for: geometry, horizontalSizeClass: .regular)
                == .sideBySide(leadingWidth: 470, gap: 11)
        )
    }

    @Test func regularWidthLandscapeWithoutFoldCapsTheTrailingColumn() {
        let geometry = FoldAwareGeometry(size: CGSize(width: 1194, height: 790))
        #expect(
            MapPanelArrangement.make(for: geometry, horizontalSizeClass: .regular)
                == .sideBySide(leadingWidth: 1194 - MapPanelArrangement.maximumTrailingWidth, gap: 0)
        )
    }

    @Test func narrowLandscapeWithoutFoldUsesHalfTheWidth() {
        let geometry = FoldAwareGeometry(size: CGSize(width: 700, height: 500))
        #expect(
            MapPanelArrangement.make(for: geometry, horizontalSizeClass: .regular)
                == .sideBySide(leadingWidth: 350, gap: 0)
        )
    }

    @Test func foldOutsideTheViewIsIgnored() {
        let geometry = FoldAwareGeometry(size: CGSize(width: 700, height: 500), verticalFold: 700...711)
        #expect(
            MapPanelArrangement.make(for: geometry, horizontalSizeClass: .regular)
                == .sideBySide(leadingWidth: 350, gap: 0)
        )
    }
}
