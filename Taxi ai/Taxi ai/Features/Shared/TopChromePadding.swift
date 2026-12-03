import SwiftUI

/// Pads a control down from the top edge by the current top safe-area inset.
///
/// Use on controls inside a container that applies `ignoresSafeArea(edges: .top)`.
struct TopChromePadding: ViewModifier {
    @Environment(\.topSafeAreaInset) private var topSafeAreaInset

    func body(content: Content) -> some View {
        content.padding(.top, ChromeLayout.topPadding(safeAreaTop: topSafeAreaInset))
    }
}

extension View {
    /// Keeps a control below the status bar when its container ignores the top safe area.
    func topChromePadding() -> some View {
        modifier(TopChromePadding())
    }
}
