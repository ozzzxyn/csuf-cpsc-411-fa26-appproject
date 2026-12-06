//
//  LessonsModel.swift
//  Language
//
//  Created by csuftitan on 12/5/26.
//

import SwiftUI
import Combine

// One phrase = one card
struct Phrase: Identifiable, Hashable {
    let text: String        // the phrase in the target language
    let reading: String?    // pronunciation or romaji (optional)
    let meaning: String     // short English meaning
    let emoji: String       // the visual
    var id: String { text }
}

// One lesson = one category (Greetings, Shopping, ...)
struct Lesson: Identifiable {
    let id: String          // unique across languages, e.g. "es-greetings"
    let title: String
    let icon: String        // SF Symbol shown on the lesson tile
    let phrases: [Phrase]
}

// Remembers which lessons are finished (your Progress tab can read this later)
class LessonProgressStore: ObservableObject {
    @Published private(set) var completed: Set<String> = []      // finished lesson ids
    @Published private(set) var learnedWords: Set<String> = []    // SavedWord ids marked "Got it"
    @Published private(set) var totalReviews = 0
    @Published private(set) var correctReviews = 0
    @Published private(set) var activeDays: Set<String> = []      // days with any study activity

    init() {
        let d = UserDefaults.standard
        completed      = Set(d.array(forKey: "completedLessons") as? [String] ?? [])
        learnedWords   = Set(d.array(forKey: "learnedWords") as? [String] ?? [])
        activeDays     = Set(d.array(forKey: "activeDays") as? [String] ?? [])
        totalReviews   = d.integer(forKey: "totalReviews")
        correctReviews = d.integer(forKey: "correctReviews")
    }

    func isCompleted(_ id: String) -> Bool { completed.contains(id) }

    func markCompleted(_ id: String) {
        completed.insert(id)
        logActivity()
        save()
    }
    func resetAll() {
        completed = []
        learnedWords = []
        activeDays = []
        totalReviews = 0
        correctReviews = 0
        save()
    }

    // Called from the flashcard study screen
    func recordReview(wordID: UUID, gotIt: Bool) {
        totalReviews += 1
        if gotIt {
            correctReviews += 1
            learnedWords.insert(wordID.uuidString)
        } else {
            learnedWords.remove(wordID.uuidString)   // missed it, so it's not learned yet
        }
        logActivity()
        save()
    }

    // MARK: Streak
    var studiedToday: Bool {
        activeDays.contains(LessonProgressStore.dayKey(Date()))
    }

    var currentStreak: Int {
        let calendar = Calendar.current
        var day = Date()
        if !studiedToday {
            // today isn't done yet; the streak is still alive if yesterday was active
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }
        var count = 0
        while activeDays.contains(LessonProgressStore.dayKey(day)) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    // MARK: Helpers
    private func logActivity() {
        activeDays.insert(LessonProgressStore.dayKey(Date()))
    }

    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()

    private static func dayKey(_ date: Date) -> String {
        dayFormatter.string(from: date)
    }

    private func save() {
        let d = UserDefaults.standard
        d.set(Array(completed), forKey: "completedLessons")
        d.set(Array(learnedWords), forKey: "learnedWords")
        d.set(Array(activeDays), forKey: "activeDays")
        d.set(totalReviews, forKey: "totalReviews")
        d.set(correctReviews, forKey: "correctReviews")
    }
}
