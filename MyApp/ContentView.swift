import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: VocabStore

    @State private var word = Language.english.sampleWord
    @State private var language: Language = .english
    @State private var result: LookupResult?
    @State private var errorMessage: String?
    @State private var rawJSON = ""

    var urlString: String {
        guard let url = DictionaryService.endpoint(for: word, language: language) else {
            return "(enter a word)"
        }
        return url.absoluteString.removingPercentEncoding ?? url.absoluteString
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
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .onSubmit { Task { await fetchWord() } }

                    Button("Look up word") {
                        Task { await fetchWord() }
                    }
                    .buttonStyle(.borderedProminent)

                    // Displays what the API is requesting
                    //Text("Method: GET").bold()
                    //Text("Endpoint: \(urlString)")
                        //.font(.caption)

                    Text("Saved words: \(store.words.count)")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if let errorMessage {
                        Text(errorMessage).foregroundColor(.red)
                    }

                    resultsSection

                    if !rawJSON.isEmpty {
                        Divider()
                        //Displays the JSON response from the API (for debugging)
                        /*Text("Raw JSON response").bold()
                        Text(rawJSON)
                            .font(.system(.caption2, design: .monospaced))
                            .textSelection(.enabled)
                         */
                    }
                }
                .padding()
            }
            .navigationTitle("Explore")
            .onChange(of: language) {
                word = language.sampleWord
                result = nil
                rawJSON = ""
                errorMessage = nil
            }
        }
    }

    // MARK: - Results + Save button
    @ViewBuilder
    var resultsSection: some View {
        if let result {
            let saved = store.isSaved(word: result.word, language: language.rawValue)

            Text("\(result.word)  \(result.reading ?? "")")
                .font(.title2)

            ForEach(result.meanings.indices, id: \.self) { i in
                let m = result.meanings[i]
                VStack(alignment: .leading, spacing: 4) {
                    if !m.partOfSpeech.isEmpty {
                        Text(m.partOfSpeech).italic()
                    }
                    Text("• \(m.definition)")
                    if let example = m.example {
                        Text("Example: \(example)")
                            .font(.callout)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Button {
                store.add(SavedWord(word: result.word,
                                    language: language.rawValue,
                                    phonetic: result.reading,
                                    meanings: result.meanings))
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
        result = nil
        rawJSON = ""

        let requestedLanguage = language
        guard let url = DictionaryService.endpoint(for: word, language: requestedLanguage) else {
            errorMessage = "Please enter a word."
            return
        }

        do {
            let data = try await DictionaryService.fetch(url)
            guard requestedLanguage == language else { return }   // user switched tabs mid-request
            rawJSON = prettyPrint(data)
            result = try DictionaryService.parse(data, word: word, language: requestedLanguage)
        } catch let error as LookupError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = "Request failed. Check your internet connection."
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
