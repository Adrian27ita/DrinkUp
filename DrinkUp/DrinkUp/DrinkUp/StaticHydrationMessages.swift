import Foundation


enum StaticHydrationMessages {

    // MARK: - Categorie di frasi (priorità: attività > temperatura > fascia oraria)

    private static let highActivity = [
        "Hai bruciato parecchie calorie oggi: reintegra con un bel bicchiere d'acqua.",
        "Bel movimento oggi! Il corpo ora ha bisogno di reidratarsi.",
        "Dopo tutta questa attività, un po' d'acqua ti rimette in sesto.",
        "Hai sudato parecchio: è il momento giusto per bere."
    ]

    private static let highTemperature = [
        "Fa caldo oggi: ricordati di bere più del solito.",
        "Con questo caldo il corpo perde acqua più in fretta: bevi qualcosa in più.",
        "Giornata calda: un bicchiere d'acqua ti aiuta a restare fresco.",
        "Il caldo di oggi merita un'idratazione extra."
    ]

    private static let morning = [ // 6-10
        "Buongiorno! Parti la giornata con un bicchiere d'acqua.",
        "Prima ancora del caffè, un po' d'acqua sveglia il corpo.",
        "Nuova giornata, nuovo obiettivo: comincia bevendo un bicchiere."
    ]

    private static let midMorning = [ // 10-14
        "A metà mattina è un buon momento per idratarti.",
        "Una pausa acqua a metà mattinata non fa mai male.",
        "Prima di pranzo, un sorso d'acqua ti aiuta a restare concentrato."
    ]

    private static let afternoon = [ // 14-18
        "Il pomeriggio è lungo: un sorso d'acqua ti aiuta a restare lucido.",
        "Il classico calo di metà pomeriggio? A volte basta un po' d'acqua.",
        "Sei a metà giornata: controlla quanto hai bevuto finora."
    ]

    private static let evening = [ // 18-22
        "La giornata volge al termine, non dimenticare l'acqua.",
        "Prima di cena, un bicchiere d'acqua è sempre una buona idea.",
        "Manca poco alla fine della giornata: sei vicino al tuo obiettivo?"
    ]

    private static let night = [ // 22-6
        "Anche di sera, ricordati di bere.",
        "Prima di andare a dormire, un ultimo sorso d'acqua.",
        "Anche a quest'ora, un po' d'acqua non guasta mai."
    ]

    /// Chiave usata per ricordare l'ultima frase mostrata, così da non ripeterla
    /// due volte di fila (persiste anche se l'app viene chiusa e riaperta).
    private static let lastMessageKey = "lastHydrationMessage"

    static func message(hour: Int, temperatureCelsius: Double, kcalBurnedToday: Double) -> String {
        let pool: [String]
        if kcalBurnedToday >= 300 {
            pool = highActivity
        } else if temperatureCelsius >= 28 {
            pool = highTemperature
        } else {
            switch hour {
            case 6..<10:  pool = morning
            case 10..<14: pool = midMorning
            case 14..<18: pool = afternoon
            case 18..<22: pool = evening
            default:      pool = night
            }
        }

        return randomMessage(from: pool)
    }

    /// Sceglie una frase a caso dal pool, evitando (quando possibile) di ripetere
    /// l'ultima frase mostrata all'utente.
    private static func randomMessage(from pool: [String]) -> String {
        guard pool.count > 1 else { return pool.first ?? "Ricordati di bere un po' d'acqua." }

        let lastMessage = UserDefaults.standard.string(forKey: lastMessageKey)
        var candidates = pool
        if let lastMessage, pool.contains(lastMessage) {
            candidates.removeAll { $0 == lastMessage }
        }

        let chosen = candidates.randomElement() ?? pool.randomElement()!
        UserDefaults.standard.set(chosen, forKey: lastMessageKey)
        return chosen
    }
}
