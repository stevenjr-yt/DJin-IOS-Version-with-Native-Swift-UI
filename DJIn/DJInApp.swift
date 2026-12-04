import SwiftUI

@main
struct DJInApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            Group {
                if appState.showSplash {
                    SplashView {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            appState.showSplash = false
                        }
                    }
                } else if appState.currentUser != nil {
                    MainTabView()
                        .environmentObject(appState)
                } else {
                    LoginView()
                        .environmentObject(appState)
                }
            }
        }
    }
}
