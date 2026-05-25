import SwiftUI

@main
struct SpendingAssistantApp: App {
    @StateObject private var auth = AuthManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(auth)
                .environmentObject(APIClient.shared)
                .environment(\.themePalette, auth.themePalette)
                .preferredColorScheme(auth.preferredColorScheme)
                .id(auth.themeGeneration)
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var auth: AuthManager

    var body: some View {
        Group {
            if auth.isLoading {
                ProgressView("Yükleniyor…")
                    .themedBackground()
            } else if auth.isAuthenticated {
                MainTabView()
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut(duration: 0.2), value: auth.isAuthenticated)
    }
}
