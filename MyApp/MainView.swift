import SwiftUI

struct MainView: View {
    var body: some View {
        TabView {
            ContentView()
                .tabItem {
                    Label("Dictionary", systemImage: "a.book.closed.fill")
                }

            LessonsView()
                .tabItem {
                    Label("Lessons", systemImage: "book")
                }

            VocabPracticeView()
                .tabItem {
                    Label("Practice", systemImage: "checkmark.circle")
                }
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
