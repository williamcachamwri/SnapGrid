import SwiftUI

@main
struct SnapGridApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // The app is an LSUIElement utility: the real UI is driven by
        // `AppDelegate` (menu bar item + Settings window). An empty `Settings`
        // scene satisfies the SwiftUI `App` contract without opening anything.
        Settings {
            EmptyView()
        }
    }
}
