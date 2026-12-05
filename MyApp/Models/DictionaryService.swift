//
//  DictionaryService.swift
//  Language
//
//  Created by csuftitan on 12/5/26.
//

import Foundation

// A sample word per language, so the screen always starts with something that works
extension Language {
    var sampleWord: String {
        switch self {
        case .english:  return "hello"
        case .spanish:  return "hola"
        case .japanese: return "こんにちは"
        }
    }
}

// What every API gets converted into
struct LookupResult {
    let word: String
    let reading: String?          // phonetic (English) or kana reading (Japanese)
    let meanings: [SavedMeaning]  // same format the flashcards already use
}

enum LookupError: LocalizedError {
    case notFound

    var errorDescription: String? {
        "Word not found, or the response wasn't in the expected format. Check the raw JSON below."
    }
}

// MARK: - English API models (Free Dictionary API)
struct Entry: Codable {
    let word: String
    let phonetic: String?
    let meanings: [Meaning]
}

struct Meaning: Codable {
    let partOfSpeech: String
    let definitions: [Definition]
}

struct Definition: Codable {
    let definition: String
    let example: String?
}

// MARK: - Japanese API models (Jisho)
struct JishoResponse: Codable {
    let data: [JishoWord]
}

struct JishoWord: Codable {
    let japanese: [JishoJapanese]
    let senses: [JishoSense]
}

struct JishoJapanese: Codable {
    let word: String?      // missing for kana-only words like こんにちは
    let reading: String?
}

struct JishoSense: Codable {
    let englishDefinitions: [String]   // decoded from english_definitions
    let partsOfSpeech: [String]        // decoded from parts_of_speech
}

// MARK: - Spanish API models (Wiktionary)
struct WiktEntry: Codable {
    let partOfSpeech: String?
    let definitions: [WiktDefinition]?
}

struct WiktDefinition: Codable {
    let definition: String?
    let examples: [String]?
}

// MARK: - Service
enum DictionaryService {

    // The URL for each language's API
    static func endpoint(for word: String, language: Language) -> URL? {
        let trimmed = word.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        switch language {
        case .english:
            guard let encoded = trimmed.lowercased()
                .addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else { return nil }
            return URL(string: "https://api.dictionaryapi.dev/api/v2/entries/en/\(encoded)")

        case .spanish:
            guard let encoded = trimmed.lowercased()
                .addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else { return nil }
            return URL(string: "https://en.wiktionary.org/api/rest_v1/page/definition/\(encoded)")

        case .japanese:
            var components = URLComponents(string: "https://jisho.org/api/v1/search/words")
            components?.queryItems = [URLQueryItem(name: "keyword", value: trimmed)]
            return components?.url
        }
    }

    // GET request. Returns the raw data even for a 404, so the raw JSON can still be shown.
    static func fetch(_ url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        // Wikimedia asks apps to identify themselves
        request.setValue("MyApp/1.0 (CSUF class project)", forHTTPHeaderField: "User-Agent")
        let (data, _) = try await URLSession.shared.data(for: request)
        return data
    }

    // Convert whichever response we got into one common format
    static func parse(_ data: Data, word: String, language: Language) throws -> LookupResult {
        do {
            switch language {
            case .english:  return try parseEnglish(data)
            case .spanish:  return try parseSpanish(data, word: word)
            case .japanese: return try parseJapanese(data, word: word)
            }
        } catch {
            throw LookupError.notFound
        }
    }

    // MARK: English
    private static func parseEnglish(_ data: Data) throws -> LookupResult {
        let entries = try JSONDecoder().decode([Entry].self, from: data)
        guard let first = entries.first else { throw LookupError.notFound }

        let meanings = entries.flatMap { entry in
            entry.meanings.compactMap { meaning -> SavedMeaning? in
                guard let def = meaning.definitions.first else { return nil }
                return SavedMeaning(partOfSpeech: meaning.partOfSpeech,
                                    definition: def.definition,
                                    example: def.example)
            }
        }
        guard !meanings.isEmpty else { throw LookupError.notFound }
        return LookupResult(word: first.word,
                            reading: entries.compactMap { $0.phonetic }.first,
                            meanings: meanings)
    }

    // MARK: Spanish (Wiktionary groups results by language code, so we take "es")
    private static func parseSpanish(_ data: Data, word: String) throws -> LookupResult {
        let decoded = try JSONDecoder().decode([String: [WiktEntry]].self, from: data)
        guard let entries = decoded["es"], !entries.isEmpty else { throw LookupError.notFound }

        let meanings = entries.compactMap { entry -> SavedMeaning? in
            guard let def = entry.definitions?.first,
                  let text = def.definition else { return nil }
            let cleaned = stripHTML(text)
            guard !cleaned.isEmpty else { return nil }

            var example: String? = nil
            if let raw = def.examples?.first {
                let cleanedExample = stripHTML(raw)
                if !cleanedExample.isEmpty { example = cleanedExample }
            }
            return SavedMeaning(partOfSpeech: entry.partOfSpeech ?? "",
                                definition: cleaned,
                                example: example)
        }
        guard !meanings.isEmpty else { throw LookupError.notFound }
        return LookupResult(word: word.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
                            reading: nil,
                            meanings: meanings)
    }

    // MARK: Japanese (Jisho)
    private static func parseJapanese(_ data: Data, word: String) throws -> LookupResult {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let decoded = try decoder.decode(JishoResponse.self, from: data)
        guard let top = decoded.data.first else { throw LookupError.notFound }

        let jp = top.japanese.first
        let headword = jp?.word ?? jp?.reading ?? word
        let reading = (jp?.word != nil) ? jp?.reading : nil   // kana-only words have no separate reading

        // Jisho leaves parts of speech empty when a sense shares the previous one's
        var lastPOS = ""
        var meanings: [SavedMeaning] = []
        for sense in top.senses.prefix(4) {
            if !sense.partsOfSpeech.isEmpty {
                lastPOS = sense.partsOfSpeech.joined(separator: ", ")
            }
            meanings.append(SavedMeaning(partOfSpeech: lastPOS,
                                         definition: sense.englishDefinitions.joined(separator: "; "),
                                         example: nil))   // Jisho's word API has no sentences
        }
        guard !meanings.isEmpty else { throw LookupError.notFound }
        return LookupResult(word: headword, reading: reading, meanings: meanings)
    }

    // Wiktionary definitions come back with HTML tags in them
    private static func stripHTML(_ text: String) -> String {
        var result = text.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        let entities = ["&amp;": "&", "&quot;": "\"", "&#39;": "'",
                        "&lt;": "<", "&gt;": ">", "&nbsp;": " "]
        for (entity, character) in entities {
            result = result.replacingOccurrences(of: entity, with: character)
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
