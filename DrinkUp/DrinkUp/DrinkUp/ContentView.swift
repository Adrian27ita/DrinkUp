import SwiftUI

struct ContentView: View {
    @AppStorage("dailyGoal") var dailyGoal: Double = 2000
    @AppStorage("weight") var weight: Double = 70
    @AppStorage("isMale") var isMale: Bool = true
    @AppStorage("isActive") var isActive: Bool = false // fallback manuale se i permessi Salute vengono negati
    @AppStorage("selectedDiet") var selectedDietRaw: String = Diet.mediterranea.rawValue
    @AppStorage("activityBonusPercentage") var activityBonusPercentage: Double = 0
    @AppStorage("isSetupComplete") var isSetupComplete: Bool = false

    @State private var showingDietPicker = false

    // Valori selezionabili nella rotellina: 30-200 kg, passi da 0.5
    private let weightOptions: [Double] = Array(stride(from: 30.0, through: 200.0, by: 0.5))

    var selectedDiet: Diet {
        Diet(rawValue: selectedDietRaw) ?? .mediterranea
    }

    /// Binding "filtrato": se il TextField produce un valore non valido (es. campo svuotato,
    /// che genera NaN), NON lo scrivo su AppStorage — mantengo l'ultimo peso valido.
    /// Così un NaN non può mai finire salvato sul disco del telefono.
    private var safeWeightBinding: Binding<Double> {
        Binding(
            get: { weight },
            set: { newValue in
                if newValue.isFinite {
                    weight = newValue
                }
            }
        )
    }
    
    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer(minLength: 10)

                // MARK: - Peso: elemento centrale e dominante della schermata
                VStack(spacing: 6) {
                    Text("Il tuo peso")
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textSecondary)

                    Text("\(weight, specifier: "%.1f") kg")
                        .font(.system(size: 54, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.accent)

                    Picker("Peso", selection: safeWeightBinding) {
                        ForEach(weightOptions, id: \.self) { value in
                            Text("\(value, specifier: "%.1f")")
                                .tag(value)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 130)
                    .clipped()
                }
                .padding(.vertical, 20)
                .padding(.horizontal)
                .frame(maxWidth: .infinity)
                .background(AppTheme.cardBackground)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(AppTheme.cardBorder, lineWidth: 1)
                )

                // MARK: - Opzioni secondarie: più compatte, meno protagoniste del peso
                VStack(spacing: 16) {
                    HStack {
                        Text("Sesso biologico")
                            .font(.subheadline)
                            .foregroundColor(AppTheme.textPrimary)
                        Spacer()
                        Picker("Sesso biologico", selection: $isMale) {
                            Text("Uomo").tag(true)
                            Text("Donna").tag(false)
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 150)
                    }

                    Button(action: { showingDietPicker = true }) {
                        HStack {
                            Text("Dieta")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textPrimary)
                            Spacer()
                            Text(selectedDiet.label)
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary)
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(AppTheme.textSecondary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Toggle("Ti alleni regolarmente?", isOn: $isActive)
                            .font(.subheadline)
                            .foregroundColor(AppTheme.textPrimary)
                        Text("Usato solo come stima se non concedi l'accesso a Salute")
                            .font(.caption2)
                            .foregroundColor(AppTheme.textSecondary)
                    }
                }
                .padding()
                .background(AppTheme.cardBackground)
                .cornerRadius(15)
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(AppTheme.cardBorder, lineWidth: 1)
                )

                Button(action: calculateAndStart) {
                    Text("Inizia a Bere")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(AppTheme.accent)
                        .cornerRadius(10)
                }

                Spacer()
            }
            .padding()
            .padding(.top, 30)
        }
        .sheet(isPresented: $showingDietPicker) {
            DietPickerSheet(selectedDietRaw: $selectedDietRaw)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }

    func calculateGoal() {
        dailyGoal = WaterCalculator.dailyGoal(
            weight: weight,
            isMale: isMale,
            diet: selectedDiet,
            activityBonusPercentage: activityBonusPercentage
        )
    }

    func calculateAndStart() {
        // Fallback: se non sappiamo ancora se HealthKit sarà autorizzato,
        // parto dal valore manuale del toggle "Ti alleni?" (+10% fisso, come il vecchio calcolo).
        activityBonusPercentage = isActive ? 0.10 : 0
        calculateGoal()

        // Chiede l'autorizzazione a HealthKit. Se concessa, il bonus manuale viene
        // sostituito dal bonus reale in tempo reale (kcal effettive). Se negata,
        // resta valido il fallback manuale calcolato sopra.
        HealthKitManager.instance.requestAuthorization { granted in
            guard granted else { return }
            HealthKitManager.instance.startObservingActiveEnergy { bonus in
                UserDefaults.standard.set(bonus, forKey: "activityBonusPercentage")

                let weight = UserDefaults.standard.double(forKey: "weight")
                let isMale = UserDefaults.standard.bool(forKey: "isMale")
                let dietRaw = UserDefaults.standard.string(forKey: "selectedDiet") ?? Diet.mediterranea.rawValue
                let diet = Diet(rawValue: dietRaw) ?? .mediterranea

                let newGoal = WaterCalculator.dailyGoal(
                    weight: weight,
                    isMale: isMale,
                    diet: diet,
                    activityBonusPercentage: bonus
                )
                UserDefaults.standard.set(newGoal, forKey: "dailyGoal")
            }
        }

        NotificationManager.instance.requestAuthorization()
        NotificationManager.instance.scheduleWaterReminder()

        isSetupComplete = true
    }
}

// MARK: - Modello Dieta (usato dal popup)
enum Diet: String, CaseIterable, Identifiable {
    case mediterranea
    case vegetariana
    case vegana
    case ipocalorica
    case ipercalorica
    case iperproteica
    case restrizioneIdrica

    var id: String { rawValue }

    var label: String {
        switch self {
        case .mediterranea: return "Mediterranea"
        case .vegetariana: return "Vegetariana"
        case .vegana: return "Vegana"
        case .ipocalorica: return "Ipocalorica / Definizione"
        case .ipercalorica: return "Ipercalorica / Bulk"
        case .iperproteica: return "Iperproteica / Chetogenica"
        case .restrizioneIdrica: return "Restrizione idrica (medica)"
        }
    }

    var percentage: Double {
        switch self {
        case .mediterranea: return 0.0
        case .vegetariana: return 0.025
        case .vegana: return 0.07
        case .ipocalorica: return 0.10
        case .ipercalorica: return 0.15
        case .iperproteica: return 0.20
        case .restrizioneIdrica: return -0.12
        }
    }
}

#Preview {
    ContentView()
}

