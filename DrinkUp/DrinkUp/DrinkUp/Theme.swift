import SwiftUI

/// Palette unica di DrinkUp, applicata a tutte le schermate.
/// Non tiene conto della Dark Mode di sistema: i colori sono sempre questi,
/// sia che il telefono sia impostato su tema chiaro o scuro.
enum AppTheme {
    // Sfondo principale: la stessa tinta azzurro-teal già usata in ContentView
    static let background = Color(hex: "85BAC7")

    // Sfondo delle card: bianco semi-trasparente, per staccarle dallo sfondo
    // mantenendo comunque la tinta di base sotto
    static let cardBackground = Color.white.opacity(0.55)
    static let cardBorder = Color.white.opacity(0.7)

    // Colore principale di bottoni/accenti: il verde-teal del bottone "Inizia a Bere"
    static let accent = Color(hex: "3F8F86")

    // Testo: blu petrolio scuro invece di bianco.
    // Su sfondo chiaro #85BAC7 dà un contrasto reale (> 7:1), su sfondo bianco delle card ancora di più.
    static let textPrimary = Color(hex: "0F2A2E")
    static let textSecondary = Color(hex: "0F2A2E").opacity(0.72)

    // Stati
    static let success = Color(hex: "2E7D6B")
    static let danger = Color(hex: "B0483E")

    // MARK: - Tipografia coerente
    // Un'unica famiglia di ruoli testuali, usata ovunque nell'app invece di
    // colori/pesi scelti caso per caso — è la base della coerenza richiesta.

    // Titoli di schermata/sezione: SEMPRE bianchi, SEMPRE su sfondo colorato
    // (barra di navigazione o SectionHeader qui sotto). Mai su sfondo chiaro.
    static let titleFont: Font = .system(.headline, design: .rounded).weight(.bold)
    static let titleColor: Color = .white

    // Corpo del testo dentro le card chiare: resta scuro per il massimo contrasto
    static let bodyFont: Font = .system(.body, design: .rounded)
    static let captionFont: Font = .system(.caption, design: .rounded).weight(.semibold)
}

/// Etichetta di sezione riutilizzabile: sfondo colore accento + testo bianco.
/// Usarla al posto di un Text() semplice per qualunque titolo di sezione,
/// così il bianco ha sempre un contrasto garantito, ovunque compaia nell'app.
struct SectionHeader: View {
    let text: String

    var body: some View {
        Text(text)
            .font(AppTheme.titleFont)
            .foregroundColor(AppTheme.titleColor)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(AppTheme.accent)
            .cornerRadius(10)
    }
}

/// Applica coerentemente la barra di navigazione color accento con titolo bianco,
/// così ogni schermata/sheet dell'app condivide lo stesso stile di intestazione.
extension View {
    func themedNavigationBar() -> some View {
        self
            .toolbarBackground(AppTheme.accent, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
