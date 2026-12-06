import SwiftUI

@main
struct MyApp: App {
    @StateObject private var store = VocabStore()
    @StateObject private var progress = LessonProgressStore()

    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(store)
                .environmentObject(progress)
        }
    }
}
