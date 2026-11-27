import Foundation
import HealthKit

/// Legge le calorie attive bruciate (fonte: Salute/qualsiasi app fitness collegata,
/// es. Apple Watch, Nike Run Club, Strava...) e le converte nel bonus percentuale
/// da sommare alla formula: +2% ogni 100 kcal bruciate, aggiornato in tempo reale.
class HealthKitManager {
    static let instance = HealthKitManager()

    private let healthStore = HKHealthStore()
    private var observerQuery: HKObserverQuery?

    private let activeEnergyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!

    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            completion(false)
            return
        }

        healthStore.requestAuthorization(toShare: nil, read: [activeEnergyType]) { success, error in
            if let error = error {
                print("Errore autorizzazione HealthKit: \(error)")
            }
            completion(success)
        }
    }

    /// Avvia un osservatore che si aggiorna ogni volta che vengono scritte nuove kcal attive
    /// (es. dopo un allenamento sincronizzato da un'app terza) e restituisce il bonus % calcolato.
    func startObservingActiveEnergy(onUpdate: @escaping (Double) -> Void) {
        // Prima lettura immediata
        fetchTodayActiveEnergy { kcal in
            onUpdate(self.bonusPercentage(for: kcal))
        }

        // Osservatore in tempo reale
        let query = HKObserverQuery(sampleType: activeEnergyType, predicate: nil) { [weak self] _, completionHandler, error in
            guard let self = self else { return }
            if let error = error {
                print("Errore osservazione HealthKit: \(error)")
                completionHandler()
                return
            }
            self.fetchTodayActiveEnergy { kcal in
                onUpdate(self.bonusPercentage(for: kcal))
                completionHandler()
            }
        }

        observerQuery = query
        healthStore.execute(query)

        healthStore.enableBackgroundDelivery(for: activeEnergyType, frequency: .immediate) { success, error in
            if let error = error {
                print("Errore background delivery: \(error)")
            }
        }
    }

    private func fetchTodayActiveEnergy(completion: @escaping (Double) -> Void) {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)

        let query = HKStatisticsQuery(quantityType: activeEnergyType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, error in
            let kcal = result?.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0
            DispatchQueue.main.async {
                completion(kcal)
            }
        }
        healthStore.execute(query)
    }

    private func bonusPercentage(for kcal: Double) -> Double {
        WaterCalculator.activityBonus(kcal: kcal)
    }
}
