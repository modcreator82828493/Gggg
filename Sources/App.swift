import SwiftUI

@main
struct HTMLViewerApp: App {
    @StateObject private var store = FileStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
