import SwiftUI

extension EnvironmentValues {
    /// The window's top safe-area inset, measured at the root view.
    ///
    /// Views inside a container that ignores the top safe area read this to
    /// keep their controls clear of the status bar and camera.
    @Entry var topSafeAreaInset: CGFloat = 0
}
