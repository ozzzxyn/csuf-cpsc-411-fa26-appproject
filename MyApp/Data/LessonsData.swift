//
//  LessonsData.swift
//  Language
//
//  Created by csuftitan on 12/5/26.
//

import Foundation

enum LessonLibrary {
    static func lessons(for language: Language) -> [Lesson] {
        switch language {
        case .english:  return english
        case .spanish:  return spanish
        case .japanese: return japanese
        }
    }

    // MARK: - Spanish
    static let spanish: [Lesson] = [
        Lesson(id: "es-greetings", title: "Greetings", icon: "hand.wave.fill", phrases: [
            Phrase(text: "Hola", reading: "OH-lah", meaning: "Hello", emoji: "👋"),
            Phrase(text: "Buenos días", reading: "BWEH-nohs DEE-ahs", meaning: "Good morning", emoji: "☀️"),
            Phrase(text: "Buenas noches", reading: "BWEH-nahs NOH-chehs", meaning: "Good night", emoji: "🌙"),
            Phrase(text: "¿Cómo estás?", reading: "KOH-moh ehs-TAHS", meaning: "How are you?", emoji: "🙂"),
            Phrase(text: "Gracias", reading: "GRAH-syahs", meaning: "Thank you", emoji: "🙏"),
            Phrase(text: "Adiós", reading: "ah-DYOHS", meaning: "Goodbye", emoji: "🚪"),
        ]),
        Lesson(id: "es-around",   title: "Getting Around", icon: "map.fill",  phrases: []),
        Lesson(id: "es-shopping", title: "Shopping",       icon: "cart.fill", phrases: []),
        Lesson(id: "es-everyday", title: "Everyday Life",  icon: "house.fill", phrases: []),
    ]

    // MARK: - Japanese
    static let japanese: [Lesson] = [
        Lesson(id: "ja-greetings", title: "Greetings", icon: "hand.wave.fill", phrases: [
            Phrase(text: "こんにちは", reading: "konnichiwa", meaning: "Hello", emoji: "👋"),
            Phrase(text: "おはようございます", reading: "ohayō gozaimasu", meaning: "Good morning", emoji: "☀️"),
            Phrase(text: "こんばんは", reading: "konbanwa", meaning: "Good evening", emoji: "🌙"),
            Phrase(text: "ありがとう", reading: "arigatō", meaning: "Thank you", emoji: "🙏"),
            Phrase(text: "すみません", reading: "sumimasen", meaning: "Excuse me", emoji: "🙇"),
            Phrase(text: "さようなら", reading: "sayōnara", meaning: "Goodbye", emoji: "🚪"),
        ]),
        Lesson(id: "ja-around",   title: "Getting Around", icon: "map.fill",  phrases: []),
        Lesson(id: "ja-shopping", title: "Shopping",       icon: "cart.fill", phrases: []),
        Lesson(id: "ja-everyday", title: "Everyday Life",  icon: "house.fill", phrases: []),
    ]

    // MARK: - English
    // "meaning" is a short explanation here, since the phrase is already English
    static let english: [Lesson] = [
        Lesson(id: "en-greetings", title: "Greetings", icon: "hand.wave.fill", phrases: [
            Phrase(text: "Hello", reading: nil, meaning: "A friendly greeting", emoji: "👋"),
            Phrase(text: "Good morning", reading: nil, meaning: "Said before noon", emoji: "☀️"),
            Phrase(text: "Good night", reading: nil, meaning: "Said at bedtime", emoji: "🌙"),
            Phrase(text: "How are you?", reading: nil, meaning: "Asking how someone is", emoji: "🙂"),
            Phrase(text: "Thank you", reading: nil, meaning: "Showing appreciation", emoji: "🙏"),
            Phrase(text: "Goodbye", reading: nil, meaning: "Said when leaving", emoji: "🚪"),
        ]),
        Lesson(id: "en-around",   title: "Getting Around", icon: "map.fill",  phrases: []),
        Lesson(id: "en-shopping", title: "Shopping",       icon: "cart.fill", phrases: []),
        Lesson(id: "en-everyday", title: "Everyday Life",  icon: "house.fill", phrases: []),
    ]
}
