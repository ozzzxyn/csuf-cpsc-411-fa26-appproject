import SwiftUI

@main
struct MyApp: App {
    @StateObject private var store = VocabStore()

    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(store)
        }
    }
}
