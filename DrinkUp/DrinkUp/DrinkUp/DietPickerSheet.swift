import SwiftUI

/// Contenuto dello sheet nativo per la scelta della dieta.
/// Presentato tramite .sheet da ContentView: l'animazione di comparsa
/// (slide-up con molla + drag-to-dismiss) è gestita interamente da iOS.
struct DietPickerSheet: View {
    @Binding var selectedDietRaw: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(Diet.allCases) { diet in
                    Button {
                        // Piccola animazione sul checkmark quando cambi selezione
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedDietRaw = diet.rawValue
                        }
                        // Breve pausa così l'utente vede il checkmark comparire
                        // prima che lo sheet si chiuda
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            dismiss()
                        }
                    } label: {
                        HStack {
                            Text(diet.label)
                                .foregroundColor(AppTheme.textPrimary)
                            Spacer()
                            if diet.rawValue == selectedDietRaw {
                                Image(systemName: "checkmark")
                                    .foregroundColor(AppTheme.accent)
                                    .fontWeight(.bold)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Che dieta segui?")
            .navigationBarTitleDisplayMode(.inline)
            .themedNavigationBar()
        }
        .preferredColorScheme(.light)   
    }
}

#Preview {
    DietPickerSheet(selectedDietRaw: .constant(Diet.mediterranea.rawValue))
}
