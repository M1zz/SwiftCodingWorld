import SwiftUI

@main
struct SwiftCodingWorldApp: App {
    var body: some Scene {
        WindowGroup {
            ProjectsHomeView()
                .frame(minWidth: 1200, minHeight: 700)
        }
        .windowStyle(.titleBar)
        .defaultSize(width: 1400, height: 900)
    }
}
