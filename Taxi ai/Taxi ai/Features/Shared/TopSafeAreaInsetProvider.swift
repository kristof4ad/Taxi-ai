import SwiftUI

/// Measures the top safe-area inset of the view it is applied to and publishes
/// it to descendants through `EnvironmentValues.topSafeAreaInset`.
///
/// Apply to a view that itself respects the safe area. The value updates when
/// the window resizes, rotates, or moves between iPhone Duo displays.
struct TopSafeAreaInsetProvider: ViewModifier {
    @State private var topSafeAreaInset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.safeAreaInsets.top
            } action: { newValue in
                topSafeAreaInset = newValue
            }
            .environment(\.topSafeAreaInset, topSafeAreaInset)
    }
}

extension View {
    /// Publishes this view's top safe-area inset to its descendants.
    func providesTopSafeAreaInset() -> some View {
        modifier(TopSafeAreaInsetProvider())
    }
}
