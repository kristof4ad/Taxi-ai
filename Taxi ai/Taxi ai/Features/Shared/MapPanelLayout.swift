import SwiftUI

/// Container for screens made of a map (or other main content) and a detail panel.
///
/// Stacks the map above the panel in compact or tall spaces. In wide
/// regular-width spaces such as iPhone Duo's inner display, the map takes the
/// leading side and the panel the trailing side, splitting at the fold. Both
/// views keep their identity and state when the arrangement changes.
struct MapPanelLayout<MapContent: View, Panel: View>: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.topSafeAreaInset) private var topSafeAreaInset
    @State private var geometry = FoldAwareGeometry()

    /// When stacked, lays the panel over the bottom of the map instead of
    /// below it, for panels drawn as a sheet with rounded top corners.
    var panelOverlapsMap = false
    /// Menu state, for screens that have a menu. Beside the map the layout
    /// shows the menu button itself, at the top-trailing corner of the panel,
    /// where the menu opens.
    var isMenuPresented: Binding<Bool>?
    @ViewBuilder var map: MapContent
    @ViewBuilder var panel: Panel

    private var arrangement: MapPanelArrangement {
        .make(for: geometry, horizontalSizeClass: horizontalSizeClass)
    }

    /// Space the panel leaves at the top when it reaches the top edge.
    private var panelTopPadding: CGFloat {
        isMenuPresented == nil
            ? topSafeAreaInset
            : ChromeLayout.panelTopPadding(safeAreaTop: topSafeAreaInset)
    }

    private var layout: AnyLayout {
        switch arrangement {
        case .stacked where panelOverlapsMap:
            AnyLayout(ZStackLayout(alignment: .bottom))
        case .stacked:
            AnyLayout(VStackLayout(spacing: 0))
        case let .sideBySide(leadingWidth, gap):
            AnyLayout(SideBySideMapPanelLayout(mapWidth: leadingWidth, gap: gap))
        }
    }

    var body: some View {
        let isSideBySide = arrangement.isSideBySide
        let menuTopPadding = ChromeLayout.topPadding(safeAreaTop: topSafeAreaInset)
        layout {
            map

            panel
                // Beside the map the panel reaches the top edge, so it leaves
                // room for the menu button; stacked, the map is above it.
                .padding(.top, isSideBySide ? panelTopPadding : 0)
                // Content sits at the bottom of the column, within thumb reach.
                .frame(maxHeight: isSideBySide ? .infinity : nil, alignment: .bottom)
                // Fill the column beside the map; stacked panels draw their own background.
                .background(isSideBySide ? AnyShapeStyle(.background) : AnyShapeStyle(.clear))
                .overlay(alignment: .topTrailing) {
                    if isSideBySide, let isMenuPresented {
                        AppMenuButton(isPresented: isMenuPresented)
                            .padding(.top, menuTopPadding)
                            .padding(.trailing, 16)
                    }
                }
        }
        .environment(\.isMapPanelSideBySide, isSideBySide)
        .onGeometryChange(for: FoldAwareGeometry.self) { proxy in
            FoldAwareGeometry(proxy)
        } action: { newValue in
            geometry = newValue
        }
    }
}
