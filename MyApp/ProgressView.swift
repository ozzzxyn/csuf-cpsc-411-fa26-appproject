import SwiftUI

struct ProgressTabView: View {
    @EnvironmentObject var store: VocabStore
    @EnvironmentObject var progress: LessonProgressStore
    @State private var showSettings = false

    // MARK: Numbers
    var learnedCount: Int {
        store.words.filter { progress.learnedWords.contains($0.id.uuidString) }.count
    }

    // Only lessons that actually have phrases count toward the total
    var allLessons: [Lesson] {
        Language.allCases.flatMap { LessonLibrary.lessons(for: $0) }.filter { !$0.phrases.isEmpty }
    }

    var lessonsDone: Int {
        allLessons.filter { progress.isCompleted($0.id) }.count
    }

    var accuracy: Double? {
        progress.totalReviews == 0 ? nil
            : Double(progress.correctReviews) / Double(progress.totalReviews)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    streakCard

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible())],
                              spacing: 14) {
                        StatTile(icon: "bookmark.fill", value: "\(store.words.count)",
                                 label: "Words saved", tint: .blue)
                        StatTile(icon: "brain.head.profile", value: "\(learnedCount)",
                                 label: "Words learned", tint: .green)
                        StatTile(icon: "book.closed.fill", value: "\(lessonsDone)/\(allLessons.count)",
                                 label: "Lessons completed", tint: .purple)
                        StatTile(icon: "arrow.triangle.2.circlepath", value: "\(progress.totalReviews)",
                                 label: "Reviews done", tint: .teal)
                    }

                    accuracyRow

                    VStack(alignment: .leading, spacing: 12) {
                        Text("By language").font(.title3).bold()
                        ForEach(Language.allCases) { lang in
                            languageCard(lang)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding()
            }
            .navigationTitle("Progress")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Label("Progress settings", systemImage: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                ProgressSettingsView()
            }
        }
    }

    // MARK: Streak
    var streakCard: some View {
        HStack(spacing: 16) {
            Image(systemName: "flame.fill")
                .font(.system(size: 44))
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(progress.currentStreak) day streak")
                    .font(.title2).bold()
                Text(progress.studiedToday ? "You've studied today" : "Study today to keep it going")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 20).fill(Color.orange.opacity(0.15)))
    }

    // MARK: Review accuracy
    var accuracyRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Review accuracy").font(.headline)
                Spacer()
                Text(accuracy.map { "\(Int($0 * 100))%" } ?? "No reviews yet")
                    .foregroundStyle(.secondary)
            }
            ProgressBar(fraction: accuracy ?? 0)
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 18).fill(Color(.secondarySystemBackground)))
    }

    // MARK: One card per language
    func languageCard(_ lang: Language) -> some View {
        let words = store.words.filter { $0.language == lang.rawValue }
        let learned = words.filter { progress.learnedWords.contains($0.id.uuidString) }.count
        let lessons = LessonLibrary.lessons(for: lang).filter { !$0.phrases.isEmpty }
        let done = lessons.filter { progress.isCompleted($0.id) }.count

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Text(lang.badge)
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.accentColor.opacity(0.15)))
                VStack(alignment: .leading, spacing: 2) {
                    Text(lang.name).font(.headline)
                    Text("\(words.count) saved · \(learned) learned")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("\(done)/\(lessons.count) lessons")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            ProgressBar(fraction: lessons.isEmpty ? 0 : Double(done) / Double(lessons.count))
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 18).fill(Color(.secondarySystemBackground)))
    }
}

// MARK: - Reusable pieces
struct StatTile: View {
    let icon: String
    let value: String
    let label: String
    var tint: Color = .accentColor

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(tint)
            Text(value)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(RoundedRectangle(cornerRadius: 18).fill(tint.opacity(0.12)))
    }
}

struct ProgressBar: View {
    let fraction: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.accentColor.opacity(0.15))
                Capsule().fill(Color.accentColor)
                    .frame(width: geo.size.width * min(max(fraction, 0), 1))
            }
        }
        .frame(height: 8)
    }
}

// MARK: - Settings sheet
struct ProgressSettingsView: View {
    @EnvironmentObject var store: VocabStore
    @EnvironmentObject var progress: LessonProgressStore
    @Environment(\.dismiss) private var dismiss

    enum PendingAction: Identifiable {
        case resetProgress, deleteWords
        var id: Self { self }

        var title: String {
            switch self {
            case .resetProgress: return "Reset all study progress?"
            case .deleteWords:   return "Delete all saved words?"
            }
        }
        var message: String {
            switch self {
            case .resetProgress:
                return "Your lessons, reviews, learned words, and streak will be cleared. This can't be undone."
            case .deleteWords:
                return "Every flashcard in your vocabulary will be removed. This can't be undone."
            }
        }
        var confirmLabel: String {
            switch self {
            case .resetProgress: return "Reset Progress"
            case .deleteWords:   return "Delete Words"
            }
        }
    }

    @State private var pending: PendingAction?
    @AppStorage("appearance") private var appearance = "system"

    var body: some View {
        NavigationStack {
            Form {
                //adds these settings for dark mode
                Section("Appearance") {
                    Picker("Theme", selection: $appearance) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                    .pickerStyle(.segmented)
                }
                Section {
                    Button("Reset study progress", role: .destructive) {
                        pending = .resetProgress
                    }
                } footer: {
                    Text("Clears completed lessons, review history, learned words, and your streak. Your saved words stay.")
                }

                Section {
                    Button("Delete all saved words", role: .destructive) {
                        pending = .deleteWords
                    }
                } footer: {
                    Text("Removes every flashcard from your vocabulary.")
                }
            }
            .navigationTitle("Progress Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .confirmationDialog(
                pending?.title ?? "",
                isPresented: Binding(get: { pending != nil },
                                     set: { if !$0 { pending = nil } }),
                titleVisibility: .visible,
                presenting: pending
            ) { action in
                Button(action.confirmLabel, role: .destructive) {
                    perform(action)
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: { action in
                Text(action.message)
            }
        }
    }

    func perform(_ action: PendingAction) {
        switch action {
        case .resetProgress: progress.resetAll()
        case .deleteWords:   store.removeAll()
        }
    }
}


#Preview {
    ProgressTabView()
        .environmentObject(VocabStore())
        .environmentObject(LessonProgressStore())
}
