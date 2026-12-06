//
//  VocabStore.swift
//  Language
//
//  Created by csuftitan on 12/5/26.
//
import SwiftUI
import Combine

enum Language: String, CaseIterable, Identifiable {
    case english = "en"
    case spanish = "es"
    case japanese = "ja"

    var id: String { rawValue }
    var name: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Spanish"
        case .japanese: return "Japanese"
        }
    }
}

// One meaning on a flashcard (the "answer" side)
struct SavedMeaning: Codable, Hashable {
    let partOfSpeech: String
    let definition: String
    let example: String?
}

// One flashcard: the word plus ALL of its meanings
struct SavedWord: Codable, Identifiable {
    var id = UUID()
    let word: String
    let language: String
    let phonetic: String?
    let meanings: [SavedMeaning]
    var dateSaved = Date()
}

class VocabStore: ObservableObject {
    @Published var words: [SavedWord] = []
    private let key = "savedWordsV2"   // new key, since the data shape changed

    init() { load() }

    func isSaved(word: String, language: String) -> Bool {
        words.contains { $0.word == word && $0.language == language }
    }

    func add(_ newWord: SavedWord) {
        guard !isSaved(word: newWord.word, language: newWord.language) else { return }
        words.append(newWord)
        save()
    }

    func remove(_ word: SavedWord) {
        words.removeAll { $0.id == word.id }
        save()
    }
    func removeAll() {
        words.removeAll()
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(words) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([SavedWord].self, from: data) {
            words = decoded
        }
    }
}
