import Foundation
import SwiftUI

@MainActor
final class AuthManager: ObservableObject {
    @Published private(set) var user: User?
    @Published private(set) var isLoading = true
    @Published var preferredColorScheme: ColorScheme?
    @Published private(set) var themePalette = AppTheme.palette(for: .light)
    @Published private(set) var themeGeneration = 0

    private let api = APIClient.shared

    var isAuthenticated: Bool { user != nil }

    init() {
        if let scheme = UserDefaults.standard.string(forKey: "theme") {
            let dark = scheme == "dark"
            preferredColorScheme = dark ? .dark : .light
            themePalette = AppTheme.palette(for: dark ? .dark : .light)
        }
        api.tokenProvider = { KeychainHelper.readToken() }
        Task { await restoreSession() }
    }

    func setTheme(_ dark: Bool) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            preferredColorScheme = dark ? .dark : .light
            themePalette = AppTheme.palette(for: dark ? .dark : .light)
            themeGeneration += 1
        }
        UserDefaults.standard.set(dark ? "dark" : "light", forKey: "theme")
    }

    func restoreSession() async {
        isLoading = true
        defer { isLoading = false }
        guard KeychainHelper.readToken() != nil else {
            user = nil
            return
        }
        do {
            user = try await api.me()
        } catch {
            KeychainHelper.deleteToken()
            user = nil
        }
    }

    func login(email: String, password: String) async throws {
        let token = try await api.login(email: email, password: password)
        KeychainHelper.saveToken(token.accessToken)
        user = try await api.me()
    }

    func register(email: String, password: String, fullName: String?) async throws {
        _ = try await api.register(email: email, password: password, fullName: fullName)
        try await login(email: email, password: password)
    }

    func logout() {
        KeychainHelper.deleteToken()
        user = nil
    }

    func refreshUser() async throws {
        user = try await api.me()
    }
}
