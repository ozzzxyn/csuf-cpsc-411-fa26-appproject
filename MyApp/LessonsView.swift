//
//  LessonsView.swift
//  MyApp
//
//  Created by csuftitan on 12/4/26.
//
import SwiftUI

// MARK: - Lesson list
struct LessonsView: View {
    @EnvironmentObject var progress: LessonProgressStore
    @State private var language: Language = .spanish

    var lessons: [Lesson] { LessonLibrary.lessons(for: language) }
    var available: [Lesson] { lessons.filter { !$0.phrases.isEmpty } }
    var doneCount: Int { available.filter { progress.isCompleted($0.id) }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Picker("Language", selection: $language) {
                        ForEach(Language.allCases) { lang in
                            Text(lang.name).tag(lang)
                        }
                    }
                    .pickerStyle(.segmented)

                    summaryBar

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())],
                              spacing: 16) {
                        ForEach(lessons) { lesson in
                            lessonTile(lesson)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Lessons")
        }
    }

    // Drawn by hand because your own ProgressView struct shares a name with SwiftUI's
    var summaryBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("\(doneCount) of \(available.count) lessons complete")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.accentColor.opacity(0.15))
                    Capsule().fill(Color.accentColor)
                        .frame(width: available.isEmpty ? 0
                               : geo.size.width * CGFloat(doneCount) / CGFloat(available.count))
                }
            }
            .frame(height: 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    func lessonTile(_ lesson: Lesson) -> some View {
        let comingSoon = lesson.phrases.isEmpty
        let done = progress.isCompleted(lesson.id)

        NavigationLink {
            LessonPlayerView(lesson: lesson, language: language)
        } label: {
            VStack(spacing: 10) {
                Image(systemName: done ? "checkmark.circle.fill" : lesson.icon)
                    .font(.system(size: 36))
                    .foregroundStyle(done ? Color.green : Color.accentColor)
                Text(lesson.title)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                Text(comingSoon ? "Coming soon" : "\(lesson.phrases.count) phrases")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(RoundedRectangle(cornerRadius: 20).fill(Color.accentColor.opacity(0.12)))
        }
        .buttonStyle(.plain)
        .disabled(comingSoon)
        .opacity(comingSoon ? 0.5 : 1)
    }
}

// MARK: - Lesson player (cards → quiz → done)
struct LessonPlayerView: View {
    let lesson: Lesson
    let language: Language

    @EnvironmentObject var store: VocabStore
    @EnvironmentObject var progress: LessonProgressStore
    @Environment(\.dismiss) private var dismiss

    enum Phase { case learn, quiz, done }
    @State private var phase: Phase = .learn
    @State private var cardIndex = 0

    @State private var quizOrder: [Phrase] = []
    @State private var quizIndex = 0
    @State private var options: [String] = []
    @State private var picked: String? = nil
    @State private var score = 0
    @State private var tookQuiz = false

    var body: some View {
        Group {
            switch phase {
            case .learn: learnView
            case .quiz:  quizView
            case .done:  doneView
            }
        }
        .navigationTitle(lesson.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Step 1 - swipe through phrase cards
    var learnView: some View {
        VStack {
            TabView(selection: $cardIndex) {
                ForEach(lesson.phrases.indices, id: \.self) { i in
                    phraseCard(lesson.phrases[i]).tag(i)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            Button {
                if cardIndex < lesson.phrases.count - 1 {
                    withAnimation { cardIndex += 1 }
                } else if lesson.phrases.count >= 2 {
                    startQuiz()
                } else {
                    finish()
                }
            } label: {
                Text(learnButtonTitle).frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding()
        }
    }

    var learnButtonTitle: String {
        if cardIndex < lesson.phrases.count - 1 { return "Next" }
        return lesson.phrases.count >= 2 ? "Start quiz" : "Finish"
    }

    func phraseCard(_ phrase: Phrase) -> some View {
        let saved = store.isSaved(word: phrase.text, language: language.rawValue)
        return VStack(spacing: 14) {
            Spacer()
            Text(phrase.emoji).font(.system(size: 90))
            Text(phrase.text)
                .font(.largeTitle).bold()
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
            if let reading = phrase.reading {
                Text(reading).font(.title3).foregroundStyle(.secondary)
            }
            Text(phrase.meaning).font(.title2)

            Button {
                store.add(SavedWord(word: phrase.text,
                                    language: language.rawValue,
                                    phonetic: phrase.reading,
                                    meanings: [SavedMeaning(partOfSpeech: "phrase",
                                                            definition: phrase.meaning,
                                                            example: nil)]))
            } label: {
                Label(saved ? "Saved" : "Save to vocabulary",
                      systemImage: saved ? "checkmark.circle.fill" : "plus.circle")
            }
            .buttonStyle(.bordered)
            .disabled(saved)
            .padding(.top, 8)
            Spacer()
        }
        .padding()
    }

    // MARK: Step 2 - tap-to-answer quiz
    @ViewBuilder
    var quizView: some View {
        if quizOrder.indices.contains(quizIndex) {
            let phrase = quizOrder[quizIndex]
            VStack(spacing: 20) {
                Text("Question \(quizIndex + 1) of \(quizOrder.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(phrase.emoji).font(.system(size: 80))
                Text(phrase.text)
                    .font(.largeTitle).bold()
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)
                if let reading = phrase.reading {
                    Text(reading).foregroundStyle(.secondary)
                }
                Spacer()

                VStack(spacing: 12) {
                    ForEach(options, id: \.self) { option in
                        Button {
                            choose(option, correct: phrase.meaning)
                        } label: {
                            Text(option)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(RoundedRectangle(cornerRadius: 14)
                                    .fill(optionColor(option, correct: phrase.meaning)))
                        }
                        .buttonStyle(.plain)
                    }
                }

                if picked != nil {
                    Button(quizIndex < quizOrder.count - 1 ? "Next" : "Finish") {
                        nextQuestion()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
            }
            .padding()
        }
    }

    func optionColor(_ option: String, correct: String) -> Color {
        guard let picked else { return Color.accentColor.opacity(0.12) }
        if option == correct { return Color.green.opacity(0.35) }
        if option == picked { return Color.red.opacity(0.35) }
        return Color.accentColor.opacity(0.12)
    }

    // MARK: Step 3 - done
    var doneView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 70))
                .foregroundStyle(.green)
            Text("Lesson complete!").font(.title).bold()
            if tookQuiz {
                Text("Quiz score: \(score) / \(quizOrder.count)")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("Back to lessons") { dismiss() }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        }
        .padding()
    }

    // MARK: Logic
    func startQuiz() {
        quizOrder = lesson.phrases.shuffled()
        quizIndex = 0
        score = 0
        tookQuiz = true
        loadQuestion()
        withAnimation { phase = .quiz }
    }

    func loadQuestion() {
        let correct = quizOrder[quizIndex]
        let wrong = lesson.phrases
            .filter { $0.meaning != correct.meaning }
            .shuffled()
            .prefix(2)
            .map { $0.meaning }
        options = ([correct.meaning] + wrong).shuffled()
        picked = nil
    }

    func choose(_ option: String, correct: String) {
        guard picked == nil else { return }
        picked = option
        if option == correct { score += 1 }
    }

    func nextQuestion() {
        if quizIndex < quizOrder.count - 1 {
            quizIndex += 1
            loadQuestion()
        } else {
            finish()
        }
    }

    func finish() {
        progress.markCompleted(lesson.id)
        withAnimation { phase = .done }
    }
}

#Preview {
    LessonsView()
        .environmentObject(LessonProgressStore())
        .environmentObject(VocabStore())
}
