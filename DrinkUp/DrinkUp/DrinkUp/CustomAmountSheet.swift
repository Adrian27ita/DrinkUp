import SwiftUI

/// Popup per registrare una quantità d'acqua a scelta, non tra i tagli fissi
/// (250/500/1000 ml). Stile coerente col resto dell'app.
struct CustomAmountSheet: View {
    @State private var amountText: String = ""
    @Environment(\.dismiss) private var dismiss

    let onConfirm: (Double) -> Void

    private var enteredAmount: Double? {
        let normalized = amountText.replacingOccurrences(of: ",", with: ".")
        guard let value = Double(normalized), value > 0, value <= 5000 else { return nil }
        return value
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "cup.and.saucer.fill")
                    .font(.system(size: 40))
                    .foregroundColor(AppTheme.accent)
                    .padding(.top, 20)

                Text("Quanti ml vuoi registrare?")
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary)

                TextField("Es. 300", text: $amountText)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                    .font(.title2)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 50)

                Button(action: confirm) {
                    Text("Aggiungi")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(enteredAmount != nil ? AppTheme.accent : AppTheme.accent.opacity(0.4))
                        .cornerRadius(10)
                }
                .padding(.horizontal, 30)
                .disabled(enteredAmount == nil)

                Spacer()
            }
            .navigationTitle("Bicchiere personalizzato")
            .navigationBarTitleDisplayMode(.inline)
            .themedNavigationBar()
        }
        .preferredColorScheme(.light)
    }

    private func confirm() {
        guard let value = enteredAmount else { return }
        onConfirm(value)
        dismiss()
    }
}

#Preview {
    CustomAmountSheet(onConfirm: { _ in })
}
