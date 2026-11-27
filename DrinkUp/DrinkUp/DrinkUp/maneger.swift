import Foundation
import UserNotifications

class NotificationManager {
    static let instance = NotificationManager() // Singleton

    // Quanti promemoria tenere sempre "in coda" e ogni quante ore
    private let numberOfReminders = 6
    private let intervalHours = 2

    func requestAuthorization() {
        let options: UNAuthorizationOptions = [.alert, .sound, .badge]
        UNUserNotificationCenter.current().requestAuthorization(options: options) { success, error in
            if let error = error {
                print("Errore: \(error)")
            } else {
                print("Permessi ottenuti!")
            }
        }
    }

    /// Programma una serie di promemoria singoli (non un'unica notifica ripetuta),
    /// ognuno con una frase diversa presa da StaticHydrationMessages in base all'ora
    /// prevista di invio — così l'utente non vede sempre lo stesso testo.
    ///
    /// Va richiamata periodicamente (ad ogni apertura dell'app) per tenere sempre
    /// "rifornita" la coda di promemoria futuri: essendo notifiche locali, una volta
    /// sparate non si rigenerano da sole.
    func scheduleWaterReminder() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        let calendar = Calendar.current
        let now = Date()

        for i in 1...numberOfReminders {
            let fireDate = calendar.date(byAdding: .hour, value: i * intervalHours, to: now) ?? now
            let hourAtFireTime = calendar.component(.hour, from: fireDate)

            let content = UNMutableNotificationContent()
            content.title = "Idratazione!"
            // Non conosciamo temperatura/attività future: usiamo solo l'ora prevista,
            // che è comunque sufficiente per dare varietà reale ai messaggi.
            content.body = StaticHydrationMessages.message(hour: hourAtFireTime, temperatureCelsius: 20, kcalBurnedToday: 0)
            content.sound = .default

            let interval = TimeInterval(i * intervalHours * 3600)
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)

            let request = UNNotificationRequest(
                identifier: "water_reminder_\(i)",
                content: content,
                trigger: trigger
            )
            center.add(request)
        }
    }
}
