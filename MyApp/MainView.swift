import SwiftUI

struct MainView: View {
    var body: some View {
        TabView {
            // 1. Home Page View
            ContentView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }

            // 2. Favorites Page View
            LessonsView()
                .tabItem {
                    Label("Lessons", systemImage: "book")
                }

            // 3. About Us Page View
            VocabPracticeView()
                .tabItem {
                    Label("Practice", systemImage: "checkmark.circle")
                }
            // 4. Login / Account Page View
            ProgressView()
                .tabItem {
                    Label("Progress", systemImage: "chart.bar")
                }
        }
    }
}

#Preview {
    MainView()
}
