import SwiftUI

/// The menu button as it appears on top of a map.
///
/// Hidden when the enclosing ``MapPanelLayout`` puts the panel beside the map,
/// because the layout then shows the button on the panel instead.
struct MapMenuButton: View {
    @Binding var isPresented: Bool

    @Environment(\.isMapPanelSideBySide) private var isSideBySide

    var body: some View {
        if !isSideBySide {
            AppMenuButton(isPresented: $isPresented)
        }
    }
}
