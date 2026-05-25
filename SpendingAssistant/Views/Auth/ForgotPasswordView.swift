import SwiftUI

struct ForgotPasswordView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.themePalette) private var p

    @State private var email = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var message = ""
    @State private var isSuccess = false
    @State private var loading = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Şifremi unuttum")
                    .font(.title2.bold())
                    .foregroundStyle(p.text)
                Text("Kayıtlı e-posta adresinizi girin ve yeni şifrenizi belirleyin.")
                    .font(.subheadline)
                    .foregroundStyle(p.textMuted)

                field("E-posta", text: $email, keyboard: .emailAddress)
                secureField("Yeni şifre", text: $newPassword)
                secureField("Yeni şifre (tekrar)", text: $confirmPassword)

                if !message.isEmpty {
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(isSuccess ? Color(hex: 0x15803D) : p.destructive)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background((isSuccess ? Color(hex: 0x15803D) : p.destructive).opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Button(loading ? "Kaydediliyor…" : "Şifreyi yenile") {
                    Task { await resetPassword() }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(loading)
            }
            .padding()
            .cardStyle()
            .padding()
        }
        .themedBackground()
        .navigationTitle("Şifre yenile")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func field(_ label: String, text: Binding<String>, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.subheadline).foregroundStyle(p.textMuted)
            TextField("", text: text)
                .keyboardType(keyboard)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .themedTextField()
        }
    }

    @ViewBuilder
    private func secureField(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.subheadline).foregroundStyle(p.textMuted)
            SecureField("", text: text).themedTextField()
        }
    }

    private func resetPassword() async {
        message = ""
        isSuccess = false
        let trimmed = email.trimmingCharacters(in: .whitespaces).lowercased()
        guard trimmed.contains("@") else {
            message = "Geçerli bir e-posta girin"
            return
        }
        guard newPassword.count >= 8 else {
            message = "Şifre en az 8 karakter olmalıdır"
            return
        }
        guard newPassword == confirmPassword else {
            message = "Şifreler eşleşmiyor"
            return
        }
        loading = true
        defer { loading = false }
        do {
            let response = try await APIClient.shared.resetPassword(email: trimmed, newPassword: newPassword)
            isSuccess = true
            message = response.mesaj
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            dismiss()
        } catch let err {
            message = (err as? LocalizedError)?.errorDescription ?? "Şifre yenilenemedi"
        }
    }
}
