import SwiftUI

struct TrackerView: View {
    @AppStorage("dailyGoal") var dailyGoal: Double = 2000
    @AppStorage("amountDrunk") var amountDrunk: Double = 0
    @AppStorage("historyLog") var historyLog: [String: Double] = [:]
    @AppStorage("isSetupComplete") var isSetupComplete: Bool = false

    // Salva le singole bevute del giorno come stringa separata da virgole (es: "250,500")
    @AppStorage("todayEntries") var todayEntries: String = ""

    // Bonus attività calcolato da HealthKit (vedi WaterCalculator) — lo riuso qui
    // per stimare le kcal bruciate oggi, da passare come contesto al messaggio.
    @AppStorage("activityBonusPercentage") var activityBonusPercentage: Double = 0

    @State private var showingHistoryModal = false
    @State private var showingCustomAmountSheet = false

    // Frase mostrata nella card in alto — calcolata al volo, nessuna dipendenza esterna
    var hydrationMessage: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let estimatedKcal = (activityBonusPercentage / 0.02) * 100
        // TODO: la temperatura qui è un segnaposto (20°C fisso), in attesa di WeatherKit.
        return StaticHydrationMessages.message(hour: hour, temperatureCelsius: 20, kcalBurnedToday: estimatedKcal)
    }

    // Converte la stringa salvata in un array di numeri
    var currentDayEntries: [Int] {
        if todayEntries.isEmpty { return [] }
        return todayEntries.components(separatedBy: ",").compactMap { Int($0) }
    }

    var remaining: Double {
        let diff = dailyGoal - amountDrunk
        return diff > 0 ? diff : 0
    }

    var extra: Double {
        let diff = amountDrunk - dailyGoal
        return diff > 0 ? diff : 0
    }

    var progressFraction: Double {
        guard dailyGoal > 0 else { return 0 }
        return min(amountDrunk / dailyGoal, 1.0)
    }

    private let gridColumns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 28) {

                        // MARK: - Messaggio di idratazione
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "sparkles")
                                .foregroundColor(AppTheme.accent)
                            Text(hydrationMessage)
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer()
                        }
                        .padding()
                        .background(AppTheme.cardBackground)
                        .cornerRadius(15)

                        // MARK: - Progresso (punto focale della schermata)
                        VStack(spacing: 14) {
                            Text(remaining > 0 ? "Rimanenti" : "Obiettivo raggiunto! 🎉")
                                .font(.headline)
                                .foregroundColor(AppTheme.textPrimary)

                            Text("\(Int(remaining)) ml")
                                .font(Font.system(size: 56, weight: .bold, design: .rounded))
                                .foregroundColor(AppTheme.accent)

                            ProgressView(value: progressFraction)
                                .tint(AppTheme.accent)
                                .padding(.horizontal, 30)

                            Text("\(Int(amountDrunk)) / \(Int(dailyGoal)) ml bevuti oggi")
                                .font(.caption)
                                .foregroundColor(AppTheme.textSecondary)

                            if extra > 0 {
                                Text("Extra: +\(Int(extra)) ml")
                                    .font(.subheadline).bold()
                                    .foregroundColor(AppTheme.success)
                            }
                        }
                        .padding(.vertical, 20)
                        .frame(maxWidth: .infinity)
                        .background(AppTheme.cardBackground)
                        .cornerRadius(18)

                        // MARK: - Modifica obiettivo (riga compatta, non più un blocco a sé)
                        HStack {
                            Text("Obiettivo giornaliero")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary)
                            Spacer()
                            Button(action: { dailyGoal -= 50 }) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(AppTheme.accent)
                            }
                            Text("\(Int(dailyGoal)) ml")
                                .font(.subheadline).bold()
                                .foregroundColor(AppTheme.textPrimary)
                                .frame(minWidth: 70)
                            Button(action: { dailyGoal += 50 }) {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(AppTheme.accent)
                            }
                        }
                        .padding(.horizontal, 4)

                        // MARK: - Aggiungi acqua
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(text: "Aggiungi acqua")
                                .padding(.horizontal, 4)

                            LazyVGrid(columns: gridColumns, spacing: 12) {
                                DrinkButton(title: "Bicchiere", amount: "±250 ml", icon: "cup.and.saucer.fill") {
                                    addWater(250)
                                }
                                DrinkButton(title: "Bottiglia piccola", amount: "500 ml", icon: "drop.circle.fill") {
                                    addWater(500)
                                }
                                DrinkButton(title: "Bottiglia grande", amount: "1000 ml", icon: "drop.triangle.fill") {
                                    addWater(1000)
                                }
                                DrinkButton(title: "Personalizzato", amount: "ml a scelta", icon: "slider.horizontal.3") {
                                    showingCustomAmountSheet = true
                                }
                            }
                        }

                        // MARK: - Cronologia
                        Button(action: { showingHistoryModal = true }) {
                            HStack {
                                Image(systemName: "clock.arrow.circlepath")
                                Text("Cronologia giornaliera")
                            }
                            .fontWeight(.semibold)
                            .foregroundColor(AppTheme.accent)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(AppTheme.cardBackground)
                            .cornerRadius(12)
                        }
                    }
                    .padding()
                    .padding(.top, 10)
                }
            }
            .navigationTitle("Tracciamento")
            // MARK: - Modale bicchiere personalizzato
            .sheet(isPresented: $showingCustomAmountSheet) {
                CustomAmountSheet { amount in
                    addWater(amount)
                }
                .presentationDetents([.height(320)])
                .presentationDragIndicator(.visible)
            }
            // MARK: - Modale della cronologia
            .sheet(isPresented: $showingHistoryModal) {
                NavigationStack {
                    VStack {
                        if currentDayEntries.isEmpty {
                            VStack(spacing: 15) {
                                Image(systemName: "drop.badge.checkmark")
                                    .font(.system(size: 50))
                                    .foregroundColor(AppTheme.textPrimary.opacity(0.4))
                                Text("Nessuna bevanda registrata oggi")
                                    .font(AppTheme.bodyFont)
                                    .foregroundColor(AppTheme.textSecondary)
                            }
                            .padding(.top, 40)
                        } else {
                            List {
                                ForEach(Array(currentDayEntries.enumerated()), id: \.offset) { index, amount in
                                    HStack {
                                        Image(systemName: getIconAndName(for: amount).icon)
                                            .foregroundColor(AppTheme.accent)
                                            .font(.title3)

                                        VStack(alignment: .leading) {
                                            Text(getIconAndName(for: amount).name)
                                                .font(AppTheme.bodyFont)
                                                .fontWeight(.medium)
                                                .foregroundColor(AppTheme.textPrimary)
                                            Text("\(amount) ml")
                                                .font(AppTheme.captionFont)
                                                .foregroundColor(AppTheme.textSecondary)
                                        }
                                    }
                                }
                                .onDelete(perform: deleteEntry)
                            }
                        }
                    }
                    .navigationTitle("Bevande di oggi")
                    .navigationBarTitleDisplayMode(.inline)
                    .themedNavigationBar()
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Chiudi") { showingHistoryModal = false }
                        }
                    }
                }
                .presentationDetents([.medium, .large])
                .preferredColorScheme(.light)
            }
        }
    }

    func addWater(_ amount: Double) {
        amountDrunk += amount

        if todayEntries.isEmpty {
            todayEntries = "\(Int(amount))"
        } else {
            todayEntries += ",\(Int(amount))"
        }

        saveToLog()
    }

    func deleteEntry(at offsets: IndexSet) {
        var entries = currentDayEntries
        for index in offsets {
            let amountToRemove = Double(entries[index])
            amountDrunk -= amountToRemove
            if amountDrunk < 0 { amountDrunk = 0 }
        }
        entries.remove(atOffsets: offsets)

        todayEntries = entries.map { String($0) }.joined(separator: ",")
        saveToLog()
    }

    func saveToLog() {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        historyLog[formatter.string(from: Date())] = amountDrunk
    }

    func getIconAndName(for amount: Int) -> (name: String, icon: String) {
        switch amount {
        case 250: return ("Bicchiere", "cup.and.saucer.fill")
        case 500: return ("Bottiglia Piccola", "drop.circle.fill")
        case 1000: return ("Bottiglia Grande", "drop.triangle.fill")
        default: return ("Acqua", "drop.fill")
        }
    }
}

// --- Componente Bottone: ora in formato verticale, compatto per la griglia 2x2 ---
struct DrinkButton: View {
    let title: String
    let amount: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(AppTheme.accent)
                Text(title)
                    .font(.subheadline).fontWeight(.bold)
                    .foregroundColor(AppTheme.textPrimary)
                    .multilineTextAlignment(.center)
                Text(amount)
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
            }
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(AppTheme.cardBackground)
            .cornerRadius(14)
        }
    }
}
#Preview {
    TrackerView()
}
