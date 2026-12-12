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
        Lesson(id: "es-around",   title: "Getting Around", icon: "map.fill",  phrases: [
            Phrase(text: "Disculpe, ¿dónde está [place]?", reading: "dees-KOOL-peh, DOHN-deh ehs-TAH [place]", meaning: "Excuse me, where is [place]?", emoji: "🤔"),
            Phrase(text: "¿Me puede mostrar en el mapa?", reading: "meh PWEH-deh mohs-TRAHR ehn ehl MAH-pah", meaning: "Could you show me on the map?", emoji: "🗺️"),
            Phrase(text: "¿Dónde está la estación / parada de autobús?", reading: "DOHN-deh ehs-TAH lah ehs-tah-SYOHN / pah-RAH-dah deh ow-toh-BOOS", meaning: "Where is the station / bus stop?", emoji: "🚏"),
            Phrase(text: "¿Puedo ir caminando?", reading: "PWEH-doh eer kah-mee-NAHN-doh", meaning: "Can I walk there?", emoji: "🚶"),
        ]),
        Lesson(id: "es-shopping", title: "Shopping",       icon: "cart.fill", phrases: [
            Phrase(text: "¿Me puedo probar esto?", reading: "meh PWEH-doh proh-BAHR EHS-toh", meaning: "Can I try this on?", emoji: "👔"),
            Phrase(text: "¿Tiene una talla más grande / más pequeña?", reading: "TYEH-neh OO-nah TAH-yah mahs GRAHN-deh / mahs peh-KEH-nyah", meaning: "Do you have a larger / smaller size?", emoji: "👕"),
            Phrase(text: "¿Dónde está la caja?", reading: "DOHN-deh ehs-TAH lah KAH-hah", meaning: "Where is the cash register?", emoji: "💵"),
            Phrase(text: "¿Me puede dar el recibo?", reading: "meh PWEH-deh dahr ehl rreh-SEE-boh", meaning: "Can I get a receipt?", emoji: "🧾"),
        ]),
        Lesson(id: "es-everyday", title: "Everyday Life",  icon: "house.fill", phrases: [
            Phrase(text: "Ya llegué.", reading: "Ya YE-geh", meaning: "I’m home", emoji: "🏠"),
            Phrase(text: "Tengo hambre. / Tengo sed.", reading: "tain-go AM-breh", meaning: "I’m hungry / I’m thirsty", emoji: "😋/"),
            Phrase(text: "Ya me voy a dormir", reading: "Ya meh voy ah dorh-mir", meaning: "I’m going to bed", emoji: "🛌"),
        ]),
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
        Lesson(id: "ja-around",   title: "Getting Around", icon: "map.fill",  phrases: [
            Phrase(text: "すみません、[place]はどこですか？", reading: "Sumimasen, [place] wa doko desu ka?", meaning: "Excuse me, where is [place]?", emoji: "🚪"),
            Phrase(text: "地図で教えてくれますか？", reading: "Chizu de oshiete kuremasu ka?", meaning: "Could you point it out on the map?", emoji: "🚪"),
            Phrase(text: "ここから遠いですか？", reading: "Koko kara tooi desu ka?", meaning: "Is it far from here?", emoji: "🚪"),
        ]),
        Lesson(id: "ja-shopping", title: "Shopping",       icon: "cart.fill", phrases: [
            Phrase(text: "見ているだけです、ありがとうございます。", reading: "Mite iru dake desu, arigatou gozaimasu.", meaning: "I'm just looking, thank you", emoji: "🙂‍↔️"),
            Phrase(text: "これを見せてもらえますか？", reading: "Kore o misete moraemasu ka?", meaning: "Can I see this?", emoji: "🤔"),
            Phrase(text: "これはいくらですか？", reading: "Kore wa ikura desu ka?", meaning: "How much is this?", emoji: "💵"),
            Phrase(text: "試着室はどこですか？", reading: "Shichakushitsu wa doko desu ka?", meaning: "Where is the fitting room?", emoji: "👗"),
            Phrase(text: "もっと大きい／小さいサイズはありますか？", reading: "Motto ookii / chiisai saizu wa arimasu ka?", meaning: "Do you have a larger / smaller size?", emoji: "👕"),
        ]),
        Lesson(id: "ja-everyday", title: "Everyday Life",  icon: "house.fill", phrases: [
            Phrase(text: "お腹が空いた／喉が渇いた。", reading: "Onaka ga suita / Nodo ga kawaita.", meaning: "I'm hungry / I'm thirsty", emoji: "😋"),
            Phrase(text: "もう寝ます。", reading: "Mou nemasu.", meaning: "I'm going to bed", emoji: "🛌"),
            Phrase(text: "どう思う？", reading: "Dou omou?", meaning: "What do you think?", emoji: "💭"),
            Phrase(text: "疲れた。", reading: "Tsukareta", meaning: "I’m tired", emoji: "😴"),
        ]),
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
        Lesson(id: "en-around",   title: "Getting Around", icon: "map.fill",  phrases: [
            Phrase(text: "Where am I?", reading: nil, meaning:"Asking for current location", emoji: "🗺️"),
            Phrase(text: "Where is the restroom?", reading: nil, meaning:"Asking where are the bathrooms", emoji: "🚻"),
            Phrase(text: "Where is a bus stop?", reading: nil, meaning:"Asking for the nearest bus stop", emoji: "🚏"),
            Phrase(text: "Where do I go?", reading: nil, meaning:"Asked when lost", emoji: "🤔"),
        ]),
        Lesson(id: "en-shopping", title: "Shopping",       icon: "cart.fill", phrases: [
            Phrase(text: "How much is this?", reading: nil, meaning:"Asking how much something costs", emoji: "💵"),
            Phrase(text: "Where is this item?", reading: nil, meaning:"Asking for where an item is located", emoji: "🏪"),
            Phrase(text: "Is there a different size?", reading: nil, meaning:"Asked when a clothing item is too small or too big", emoji: "👕"),
        ]),
        Lesson(id: "en-everyday", title: "Everyday Life",  icon: "house.fill", phrases: [
            Phrase(text: "What do you think about [topic]?", reading: nil, meaning:"Asking for thoughts", emoji: "🤔"),
            Phrase(text: "What time works for you?", reading: nil, meaning:"Asked when scheduling something", emoji: "🕰️"),
            Phrase(text: "Do you happen to have a [item]?", reading: nil, meaning:"Asking to borrow something", emoji: "❓"),
        ]),
    ]
}
