import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var auth: AuthManager
    @EnvironmentObject private var api: APIClient
    @Environment(\.themePalette) private var p

    @State private var fullName = ""
    @State private var email = ""
    @State private var apiURL = ""
    @State private var profileMsg = ""
    @State private var profileLoading = false

    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var securityMsg = ""
    @State private var securityLoading = false

    var body: some View {
        Form {
            Section("Profilim") {
                TextField("Ad soyad", text: $fullName)
                TextField("E-posta", text: $email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                if !profileMsg.isEmpty {
                    Text(profileMsg)
                        .font(.caption)
                        .foregroundStyle(profileMsg.contains("güncellendi") ? Color(hex: 0x15803D) : p.destructive)
                }
                Button(profileLoading ? "Kaydediliyor…" : "Profili kaydet") {
                    Task { await saveProfile() }
                }
                .disabled(profileLoading)
            }

            Section("Şifre ve güvenlik") {
                SecureField("Mevcut şifre", text: $currentPassword)
                SecureField("Yeni şifre", text: $newPassword)
                SecureField("Yeni şifre (tekrar)", text: $confirmPassword)
                if !securityMsg.isEmpty {
                    Text(securityMsg)
                        .font(.caption)
                        .foregroundStyle(securityMsg.contains("başarıyla") ? Color(hex: 0x15803D) : p.destructive)
                }
                Button(securityLoading ? "Kaydediliyor…" : "Şifreyi değiştir") {
                    Task { await changePassword() }
                }
                .disabled(securityLoading)
            }

            Section("API bağlantısı") {
                TextField("Backend URL", text: $apiURL)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
                Text("Simülatör: http://192.168.1.87:8000 · Gerçek cihaz: Mac IP adresiniz")
                    .font(.caption2)
                    .foregroundStyle(p.textMuted)
                Button("API adresini kaydet") {
                    api.baseURL = apiURL.trimmingCharacters(in: .whitespaces)
                }
            }

            Section("Görünüm") {
                Picker("Tema", selection: Binding(
                    get: { auth.preferredColorScheme == .dark },
                    set: { auth.setTheme($0) }
                )) {
                    Text("Aydınlık").tag(false)
                    Text("Karanlık").tag(true)
                }
                .pickerStyle(.segmented)
            }
        }
        .scrollContentBackground(.hidden)
        .background(p.background)
        .navigationTitle("Hesap ayarları")
        .onAppear {
            if let user = auth.user {
                fullName = user.fullName ?? ""
                email = user.email
            }
            apiURL = api.baseURL
        }
    }

    private func saveProfile() async {
        profileMsg = ""
        let trimmedEmail = email.trimmingCharacters(in: .whitespaces)
        guard trimmedEmail.contains("@") else {
            profileMsg = "Geçerli bir e-posta girin"
            return
        }
        profileLoading = true
        defer { profileLoading = false }
        do {
            _ = try await api.updateProfile(
                email: trimmedEmail,
                fullName: fullName.trimmingCharacters(in: .whitespaces).nilIfEmpty
            )
            try await auth.refreshUser()
            profileMsg = "Profil bilgileriniz güncellendi."
        } catch let err {
            profileMsg = (err as? LocalizedError)?.errorDescription ?? "Güncellenemedi"
        }
    }

    private func changePassword() async {
        securityMsg = ""
        guard currentPassword.count >= 6, newPassword.count >= 6 else {
            securityMsg = "Şifreler en az 6 karakter olmalı"
            return
        }
        guard newPassword == confirmPassword else {
            securityMsg = "Yeni şifreler eşleşmiyor"
            return
        }
        securityLoading = true
        defer { securityLoading = false }
        do {
            _ = try await api.changePassword(current: currentPassword, new: newPassword)
            currentPassword = ""
            newPassword = ""
            confirmPassword = ""
            securityMsg = "Şifreniz başarıyla değiştirildi."
        } catch let err {
            securityMsg = (err as? LocalizedError)?.errorDescription ?? "Şifre değiştirilemedi"
        }
    }
}

private extension String {
    var nilIfEmpty: String? {
        let t = trimmingCharacters(in: .whitespaces)
        return t.isEmpty ? nil : t
    }
}
