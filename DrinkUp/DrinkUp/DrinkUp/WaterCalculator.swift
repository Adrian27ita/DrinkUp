import Foundation

/// Formula di calcolo del fabbisogno idrico giornaliero.
///
/// dailyGoal = (kg * 30ml) + margine fisso 10% + 15% se uomo biologico
///           + bonus/malus stagione + %dieta + %attività fisica in tempo reale
///
/// Tutte le percentuali sono calcolate sulla base (kg * 30ml).
enum WaterCalculator {

    /// Peso minimo/massimo accettati, per evitare risultati assurdi o non calcolabili
    static let minValidWeight: Double = 20
    static let maxValidWeight: Double = 300

    static func dailyGoal(weight: Double, isMale: Bool, diet: Diet, activityBonusPercentage: Double, date: Date = Date()) -> Double {
        // Se il peso non è un numero valido (NaN, infinito, zero, negativo o fuori range),
        // uso un valore di sicurezza invece di propagare NaN in tutta l'app.
        let safeWeight: Double
        if weight.isFinite && weight >= minValidWeight && weight <= maxValidWeight {
            safeWeight = weight
        } else {
            safeWeight = 70 // fallback ragionevole
        }

        let base = safeWeight * 30.0

        var percentage: Double = 0.10 // margine fisso sempre applicato
        if isMale {
            percentage += 0.15
        }
        percentage += seasonBonus(for: date)
        percentage += diet.percentage
        percentage += activityBonusPercentage

        let result = base + (base * percentage)

        // Ultima rete di sicurezza: se per qualsiasi motivo il risultato non fosse
        // un numero valido, non lo restituisco mai.
        return result.isFinite && result > 0 ? result : base
    }

    /// Stagione calcolata automaticamente dal mese (emisfero nord / Italia)
    static func seasonBonus(for date: Date = Date()) -> Double {
        let month = Calendar.current.component(.month, from: date)
        switch month {
        case 6, 7, 8:   return 0.05   // Estate
        case 3, 4, 5:   return 0.03   // Primavera
        case 9, 10, 11: return 0.0    // Autunno
        default:        return -0.01  // Inverno (12, 1, 2)
        }
    }

    /// +2% ogni 100 kcal bruciate (arrotondato per difetto a scaglioni di 100)
    static func activityBonus(kcal: Double) -> Double {
        floor(kcal / 100.0) * 0.02
    }
}
