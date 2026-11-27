import SwiftUI

/// Schermata di caricamento mostrata brevemente all'avvio dell'app,
/// prima di ContentView (o della TabView, se il setup è già stato completato).
struct SplashView: View {
    var body: some View {
        ZStack {
           // AppTheme.background.ignoresSafeArea()
            Color.white
                .ignoresSafeArea()
            VStack(spacing: 12) {
                Image(systemName: "drop.fill")
                    .font(.system(size: 44))
                    .foregroundColor(AppTheme.accent)

                Text("DrinkUp")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.textPrimary)
            }
        }
    }
}

#Preview {
    SplashView()
}
