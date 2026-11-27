import SwiftUI

struct HistoryView: View {
    @AppStorage("historyLog") var historyLog: [String: Double] = [:]
    @AppStorage("dailyGoal") var dailyGoal: Double = 2000
    @AppStorage("amountDrunk") var amountDrunk: Double = 0
    @AppStorage("todayEntries") var todayEntries: String = ""
    @AppStorage("isSetupComplete") var isSetupComplete: Bool = false
    
    // NUOVO: Stato per tenere traccia del giorno selezionato dall'utente (inizialmente Oggi)
    @State private var selectedDate: Date = Date()

    /// dailyGoal "protetto": non è mai 0, NaN o infinito, quindi le divisioni
    /// e le conversioni a Int in questa view non possono mai crashare.
    private var safeDailyGoal: Double {
        dailyGoal.isFinite && dailyGoal > 0 ? dailyGoal : 2000
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                VStack(spacing: 20) {
                    // Intestazione interna
                    VStack(spacing: 8) {
                        SectionHeader(text: "I tuoi progressi")
                        Text("Tocca un giorno per vedere il riepilogo")
                            .font(AppTheme.captionFont)
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    .padding(.top, 10)

                    // BARRA CALENDARIO SETTIMANALE INTERATTIVA
                    HStack(spacing: 4) {
                        ForEach(0..<7, id: \.self) { index in
                            let date = Calendar.current.date(byAdding: .day, value: -(6 - index), to: Date())!

                            DayCircleView(
                                date: date,
                                intake: getIntake(for: date),
                                goal: safeDailyGoal,
                                isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate)
                            )
                            .onTapGesture {
                                withAnimation(.spring()) {
                                    selectedDate = date
                                }
                            }
                        }
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 6)
                    .background(AppTheme.cardBackground)
                    .cornerRadius(15)

                    // --- CARD RECAP DETTAGLIATO DEL GIORNO SELEZIONATO ---
                    let selectedIntake = getIntake(for: selectedDate)
                    let percentage = min(Int((selectedIntake / safeDailyGoal) * 100), 100)

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(formatSelectedDate(selectedDate))
                                .font(.headline)
                                .foregroundColor(AppTheme.textPrimary)
                            Spacer()
                            if Calendar.current.isDateInToday(selectedDate) {
                                Text("Oggi")
                                    .font(.caption).bold()
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(AppTheme.accent.opacity(0.15))
                                    .foregroundColor(AppTheme.accent)
                                    .cornerRadius(8)
                            }
                        }

                        HStack(spacing: 18) {
                            // Cerchio di progresso grafico per il giorno selezionato
                            ZStack {
                                Circle()
                                    .stroke(AppTheme.accent.opacity(0.15), lineWidth: 5)
                                    .frame(width: 50, height: 50)
                                Circle()
                                    .trim(from: 0.0, to: CGFloat(min(selectedIntake / safeDailyGoal, 1.0)))
                                    .stroke(selectedIntake >= safeDailyGoal * 0.75 ? AppTheme.success : AppTheme.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                                    .frame(width: 50, height: 50)
                                    .rotationEffect(Angle(degrees: -90))

                                Text("\(percentage)%")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(AppTheme.textPrimary)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Acqua assunta")
                                    .font(AppTheme.captionFont)
                                    .foregroundColor(AppTheme.textSecondary)
                                HStack(alignment: .bottom, spacing: 4) {
                                    Text("\(Int(selectedIntake))")
                                        .font(.title2).bold()
                                        .foregroundColor(selectedIntake >= safeDailyGoal * 0.75 ? AppTheme.success : AppTheme.accent)
                                    Text("/ \(Int(safeDailyGoal)) ml")
                                        .font(AppTheme.bodyFont)
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                            }
                        }
                    }
                    .padding()
                    .background(AppTheme.cardBackground)
                    .cornerRadius(15)

                    // SCHEDA INFORMATIVA SOGLIA MINIMA
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("Traguardo minimo (3/4)", systemImage: "checkmark.shield.fill")
                                .foregroundColor(AppTheme.success)
                                .font(AppTheme.bodyFont)
                            Spacer()
                            Text("\(Int(safeDailyGoal * 0.75)) ml")
                                .font(AppTheme.bodyFont).bold()
                                .foregroundColor(AppTheme.textPrimary)
                        }
                    }
                    .padding()
                    .background(AppTheme.cardBackground)
                    .cornerRadius(15)

                    Spacer()

                    // TASTO RESET E RICALCOLA
                    Button(action: {
                        amountDrunk = 0
                        todayEntries = ""
                        isSetupComplete = false
                    }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Modifica peso")
                        }
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.danger)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.danger, lineWidth: 2))
                    }
                }
                .padding()
            }
            .navigationTitle("Storico")
        }
    }
    
    func getIntake(for date: Date) -> Double {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        return historyLog[formatter.string(from: date)] ?? 0
    }
    
    func formatSelectedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "it_IT")
        formatter.dateFormat = "EEEE d MMMM" // Es: "Venerdì 29 Maggio"
        return formatter.string(from: date).capitalized
    }
}

// --- Componente: Singolo cerchietto del giorno stilizzato ---
struct DayCircleView: View {
    let date: Date
    let intake: Double
    let goal: Double
    let isSelected: Bool // Rileva se questo giorno è cliccato dall'utente
    
    var isSuccess: Bool {
        intake >= (goal * 0.75)
    }
    
    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    var body: some View {
        VStack(spacing: 6) {
            // Nome del Giorno (es. Lun)
            Text(getDayName())
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(isToday ? AppTheme.accent : AppTheme.textSecondary)
            
            ZStack {
                Circle()
                    .frame(width: 38, height: 38)
                    .foregroundColor(isSuccess ? AppTheme.success : AppTheme.accent.opacity(0.15))
                
                if isSuccess {
                    Image(systemName: "checkmark")
                        .foregroundColor(.white)
                        .font(.system(size: 12, weight: .bold))
                } else {
                    Text(getDayNumber())
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(isToday ? AppTheme.accent : AppTheme.textPrimary)
                }
            }
            // Evidenzia visivamente il giorno selezionato o il giorno corrente
            .overlay(
                Circle()
                    .stroke(isSelected ? AppTheme.textPrimary : (isToday ? AppTheme.accent.opacity(0.4) : Color.clear), lineWidth: isSelected ? 2.5 : 1)
            )
            
            // Mostra i ml esatti consumati sotto ciascun giorno
            VStack(spacing: 0) {
                Text("\(Int(intake))")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(intake > 0 ? (isSuccess ? AppTheme.success : AppTheme.accent) : AppTheme.textSecondary)
                Text("ml")
                    .font(.system(size: 8))
                    .foregroundColor(AppTheme.textSecondary)
            }
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        // Aggiunge un leggero sfondo al giorno attualmente selezionato
        .background(isSelected ? AppTheme.accent.opacity(0.12) : Color.clear)
        .cornerRadius(10)
    }
    
    func getDayName() -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "it_IT")
        f.dateFormat = "E"
        return f.string(from: date).replacingOccurrences(of: ".", with: "").capitalized
    }
    
    func getDayNumber() -> String {
        let f = DateFormatter()
        f.dateFormat = "d"
        return f.string(from: date)
    }
}

#Preview {
    HistoryView()
}
