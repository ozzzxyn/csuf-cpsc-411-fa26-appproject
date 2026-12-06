//
//  VocabPracticeView.swift
//  MyApp
//
//  Created by csuftitan on 12/4/26.
//

import SwiftUI

// Placeholder icons: change the string names later (same SF Symbols library)
extension Language {
    var badge: String {
        switch self {
        case .english:  return "EN"
        case .spanish:  return "ES"
        case .japanese: return "日本"
        }
    }
}

// MARK: - Practice screen
struct VocabPracticeView: View {
    @EnvironmentObject var store: VocabStore
    @Namespace private var namespace          // lets the buttons "fly" between layouts

    @State private var selected: Language? = nil
    @State private var studyDeck: [SavedWord] = []
    @State private var showStudy = false

    // Saved cards for the chosen language
    var cards: [SavedWord] {
        guard let selected else { return [] }
        return store.words.filter { $0.language == selected.rawValue }
    }

    var body: some View {
        NavigationStack {
            VStack {
                if selected == nil {
                    // Start state: 3 big buttons centered
                    Spacer()
                    HStack(spacing: 28) {
                        ForEach(Language.allCases) { lang in
                            languageButton(lang, size: 84)
                        }
                    }
                    Spacer()
                } else {
                    // Selected state: buttons fly to the top, grid appears below
                    HStack(spacing: 28) {
                        ForEach(Language.allCases) { lang in
                            languageButton(lang, size: 52)
                        }
                    }
                    .padding(.top, 8)

                    cardGrid
                        .transition(.opacity.combined(with: .move(edge: .bottom)))

                    Button {
                        studyDeck = cards.shuffled()
                        showStudy = true
                    } label: {
                        Label("Practice all (\(cards.count))", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(cards.isEmpty)
                    .padding()
                }
            }
            .navigationTitle("Practice")
            .navigationDestination(isPresented: $showStudy) {
                StudyView(deck: studyDeck)
            }
        }
    }

    // MARK: - Circular language button
    func languageButton(_ lang: Language, size: CGFloat) -> some View {
        Button {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.75)) {
                // tapping the active one again sends everything back to the center
                selected = (selected == lang) ? nil : lang
            }
        } label: {
            VStack(spacing: 6) {
                Text(lang.badge)
                    .font(.system(size: size * 0.38, weight: .bold))
                    .minimumScaleFactor(0.5)
                    .frame(width: size, height: size)
                    .foregroundStyle(selected == lang ? Color.white : Color.accentColor)
                    .background(
                        Circle().fill(selected == lang ? Color.accentColor
                                                       : Color.accentColor.opacity(0.15))
                    )
            }
        }
        .buttonStyle(.plain)
        .matchedGeometryEffect(id: lang.id, in: namespace)
    }

    // MARK: - Camera-roll style grid
    @ViewBuilder
    var cardGrid: some View {
        if cards.isEmpty {
            ContentUnavailableView("No saved words yet",
                                   systemImage: "tray",
                                   description: Text("Save words from the Dictionary tab and they'll show up here."))
                .frame(maxHeight: .infinity)
        } else {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
                    ForEach(cards) { card in
                        Button {
                            studyDeck = [card]
                            showStudy = true
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.accentColor.opacity(0.12))
                                VStack(spacing: 4) {
                                    Text(card.word)
                                        .font(.headline)
                                        .multilineTextAlignment(.center)
                                        .minimumScaleFactor(0.6)
                                    Text("\(card.meanings.count) meaning\(card.meanings.count == 1 ? "" : "s")")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(8)
                            }
                            .aspectRatio(1, contentMode: .fit)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button("Delete", role: .destructive) { store.remove(card) }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 12)
            }
        }
    }
}

// MARK: - Study screen (flip card, Again / Got it)
struct StudyView: View {
    @State private var queue: [SavedWord]
    @State private var flipped = false
    @EnvironmentObject var progress: LessonProgressStore

    init(deck: [SavedWord]) {
        _queue = State(initialValue: deck)
    }

    var body: some View {
        VStack(spacing: 20) {
            if let card = queue.first {
                Text("\(queue.count) left")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                ZStack {
                    cardFront(card).opacity(flipped ? 0 : 1)
                    cardBack(card)
                        .opacity(flipped ? 1 : 0)
                        .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0)) // keeps text un-mirrored
                }
                .frame(maxWidth: .infinity)
                .frame(height: 380)
                .background(RoundedRectangle(cornerRadius: 24).fill(Color(.secondarySystemBackground)))
                .rotation3DEffect(.degrees(flipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))
                .animation(.easeInOut(duration: 0.4), value: flipped)
                .onTapGesture { flipped.toggle() }
                .padding(.horizontal)

                if flipped {
                    HStack(spacing: 16) {
                        Button { again() } label: {
                            Text("Again").frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.red)

                        Button { gotIt() } label: {
                            Text("Got it").frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                    }
                    .controlSize(.large)
                    .padding(.horizontal)
                } else {
                    Button("Show answer") { flipped = true }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                }
            } else {
                Spacer()
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.green)
                Text("Session complete")
                    .font(.title2).bold()
                Spacer()
            }
        }
        .padding(.top)
        .navigationTitle("Study")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Card faces
    func cardFront(_ card: SavedWord) -> some View {
        VStack(spacing: 8) {
            Text(card.word).font(.largeTitle).bold()
            if let phonetic = card.phonetic {
                Text(phonetic).foregroundStyle(.secondary)
            }
            Text("Tap to flip")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .padding(.top, 20)
        }
        .padding()
    }

    func cardBack(_ card: SavedWord) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(card.meanings, id: \.self) { m in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(m.partOfSpeech).italic().foregroundStyle(.secondary)
                        Text(m.definition)
                        if let example = m.example {
                            Text(example)
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Actions
    func gotIt() {
        if let card = queue.first { progress.recordReview(wordID: card.id, gotIt: true) }
        advance { queue.removeFirst() }
    }

    func again() {
        if let card = queue.first { progress.recordReview(wordID: card.id, gotIt: false) }
        advance { queue.append(queue.removeFirst()) }
    }

    // Resets the flip without animating, so the next card doesn't flash its answer
    func advance(_ change: () -> Void) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            flipped = false
            change()
        }
    }
}

#Preview {
    VocabPracticeView()
        .environmentObject(VocabStore())
        .environmentObject(LessonProgressStore())
}
