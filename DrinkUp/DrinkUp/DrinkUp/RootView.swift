import SwiftUI
internal import Combine

/// Gestisce la sequenza di avvio: mostra SplashView per un istante,
/// poi passa a ContentView (primo avvio) o alla TabView (setup già fatto).
struct RootView: View {
    @AppStorage("isSetupComplete") var isSetupComplete: Bool = false
    @AppStorage("lastEntryDate") var lastEntryDate: String = ""
    @AppStorage("amountDrunk") var amountDrunk: Double = 0
    @AppStorage("todayEntries") var todayEntries: String = ""

    @State private var showSplash = true
    @Environment(\.scenePhase) private var scenePhase

    // Controlla se è cambiato giorno ogni 30 secondi, mentre l'app è aperta.
    // Copre il caso in cui l'app resta in primo piano a cavallo della mezzanotte.
    private let midnightCheckTimer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            if showSplash {
                SplashView()
                    .transition(.opacity)
            } else if isSetupComplete {
                TabView {
                    TrackerView()
                        .tabItem {
                            Label("Idratazione", systemImage: "drop.fill")
                        }

                    HistoryView()
                        .tabItem {
                            Label("Storico", systemImage: "calendar")
                        }
                }
                .tint(AppTheme.accent)
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
            } else {
                ContentView()
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }
        }
        .onAppear {
            sanitizeStoredValuesIfNeeded()
            checkIfNewDay()

            // Splash visibile per ~1.4 secondi, poi transizione verso la schermata giusta
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                    showSplash = false
                }
            }
        }
        // Ogni volta che l'app torna in primo piano (es. il tuo amico la riapre
        // il giorno dopo senza averla mai chiusa del tutto), ricontrolliamo la data.
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                checkIfNewDay()
                NotificationManager.instance.scheduleWaterReminder()
            }
        }
        // Controllo periodico: copre il caso limite in cui l'app resta aperta
        // e visibile proprio a cavallo della mezzanotte, senza mai andare in background.
        .onReceive(midnightCheckTimer) { _ in
            checkIfNewDay()
        }
    }

    /// Controlla i valori numerici salvati sul disco (peso, obiettivo giornaliero, litri bevuti).
    /// Se uno di questi è corrotto — NaN, infinito, o assurdo (es. campo svuotato in passato) —
    /// lo ripristina a un valore sicuro invece di lasciarlo propagare e far crashare l'app
    /// al primo Int(valore) incontrato in qualunque schermata.
    func sanitizeStoredValuesIfNeeded() {
        let defaults = UserDefaults.standard

        let weight = defaults.double(forKey: "weight")
        if !weight.isFinite || weight < WaterCalculator.minValidWeight || weight > WaterCalculator.maxValidWeight {
            defaults.set(70.0, forKey: "weight")
        }

        let dailyGoal = defaults.double(forKey: "dailyGoal")
        if !dailyGoal.isFinite || dailyGoal <= 0 {
            defaults.set(2000.0, forKey: "dailyGoal")
        }

        let amountDrunk = defaults.double(forKey: "amountDrunk")
        if !amountDrunk.isFinite || amountDrunk < 0 {
            defaults.set(0.0, forKey: "amountDrunk")
        }

        let activityBonus = defaults.double(forKey: "activityBonusPercentage")
        if !activityBonus.isFinite {
            defaults.set(0.0, forKey: "activityBonusPercentage")
        }
    }

    func checkIfNewDay() {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        let today = formatter.string(from: Date())

        if lastEntryDate != today {
            amountDrunk = 0
            todayEntries = ""
            lastEntryDate = today
        }
    }
}

#Preview {
    RootView()
}
