import SwiftUI

@main
struct MyApp: App {
    @StateObject private var store = VocabStore()
    @StateObject private var progress = LessonProgressStore()
    @AppStorage("appearance") private var appearance = "system"
    
    // adds light and dark mode
    var colorScheme: ColorScheme? {
            switch appearance {
            case "light": return .light
            case "dark":  return .dark
            default:      return nil
            }
        }

    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(store)
                .environmentObject(progress)
                .preferredColorScheme(colorScheme)
        }
    }
}
