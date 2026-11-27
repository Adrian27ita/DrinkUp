import SwiftUI

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        return .portrait // Forza l'app a rimanere SOLO in verticale
    }
}

@main
struct DrinkUpApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}



