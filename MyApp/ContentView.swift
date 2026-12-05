import SwiftUI

// MARK: - API models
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

// MARK: - View
struct ContentView: View {
    @EnvironmentObject var store: VocabStore

    @State private var word = "hello"
    @State private var language: Language = .english
    @State private var entries: [Entry] = []
    @State private var errorMessage: String?
    @State private var rawJSON = ""

    var urlString: String {
        "https://api.dictionaryapi.dev/api/v2/entries/\(language.rawValue)/\(word)"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Picker("Language", selection: $language) {
                        ForEach(Language.allCases) { lang in
                            Text(lang.name).tag(lang)
                        }
                    }
                    .pickerStyle(.segmented)

                    TextField("Enter a word", text: $word)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.none)

                    Button("Look up word") {
                        Task { await fetchWord() }
                    }
                    .buttonStyle(.borderedProminent)

                    // These two lines are what your screenshot needs to show
                    Text("Method: GET").bold()
                    Text("Endpoint: \(urlString)")
                        .font(.caption)

                    Text("Saved words: \(store.words.count)")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if let errorMessage {
                        Text(errorMessage).foregroundColor(.red)
                    }

                    if !entries.isEmpty {
                        resultsSection
                    }

                    if !rawJSON.isEmpty {
                        Divider()
                        Text("Raw JSON response").bold()
                        Text(rawJSON)
                            .font(.system(.caption2, design: .monospaced))
                            .textSelection(.enabled)
                    }
                }
                .padding()
            }
            .navigationTitle("Explore")
            .onChange(of: language) {
                entries = []
                rawJSON = ""
                errorMessage = nil
            }
        }
    }

    // One part of speech + its first definition + a Save button

    // MARK: - API call
    
    // All meanings from the API response, flattened into one list
    var combinedMeanings: [SavedMeaning] {
        entries.flatMap { entry in
            entry.meanings.compactMap { meaning in
                guard let def = meaning.definitions.first else { return nil }
                return SavedMeaning(partOfSpeech: meaning.partOfSpeech,
                                    definition: def.definition,
                                    example: def.example)
            }
        }
    }

    @ViewBuilder
    var resultsSection: some View {
        if let first = entries.first {
            let phonetic = entries.compactMap { $0.phonetic }.first
            let saved = store.isSaved(word: first.word, language: language.rawValue)

            Text("\(first.word)  \(phonetic ?? "")")
                .font(.title2)

            ForEach(combinedMeanings.indices, id: \.self) { i in
                let m = combinedMeanings[i]
                VStack(alignment: .leading, spacing: 4) {
                    Text(m.partOfSpeech).italic()
                    Text("• \(m.definition)")
                    if let example = m.example {
                        Text("Example: \(example)")
                            .font(.callout)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Button {
                store.add(SavedWord(word: first.word,
                                    language: language.rawValue,
                                    phonetic: phonetic,
                                    meanings: combinedMeanings))
            } label: {
                Label(saved ? "Saved to vocabulary" : "Save to vocabulary",
                      systemImage: saved ? "checkmark.circle.fill" : "plus.circle")
            }
            .buttonStyle(.borderedProminent)
            .disabled(saved)
        }
    }
    // MARK: - API call
    func fetchWord() async {
        errorMessage = nil
        let trimmed = word.trimmingCharacters(in: .whitespaces)

        // Percent-encoding matters for Japanese characters in the URL
        guard !trimmed.isEmpty,
              let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "https://api.dictionaryapi.dev/api/v2/entries/\(language.rawValue)/\(encoded)")
        else {
            errorMessage = "Please enter a valid word."
            return
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            rawJSON = prettyPrint(data)
            entries = try JSONDecoder().decode([Entry].self, from: data)
        } catch {
            entries = []
            errorMessage = "Word not found or request failed."
        }
    }

    func prettyPrint(_ data: Data) -> String {
        guard
            let object = try? JSONSerialization.jsonObject(with: data),
            let pretty = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted]),
            let string = String(data: pretty, encoding: .utf8)
        else { return String(data: data, encoding: .utf8) ?? "" }
        return string
    }
}



#Preview {
    ContentView()
        .environmentObject(VocabStore())
}
