import SwiftUI

struct RegisterView: View {
    @EnvironmentObject private var auth: AuthManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.themePalette) private var p

    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var errorMessage = ""
    @State private var loading = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Kayıt ol")
                    .font(.title2.bold())
                    .foregroundStyle(p.text)

                Group {
                    labeledField("Ad soyad", text: $fullName)
                    labeledField("E-posta", text: $email)
                    labeledSecure("Şifre", text: $password)
                    labeledSecure("Şifre (tekrar)", text: $confirmPassword)
                }

                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .font(.subheadline)
                        .foregroundStyle(p.destructive)
                }

                Button(loading ? "Kaydediliyor…" : "Hesap oluştur") {
                    Task { await register() }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(loading)
            }
            .padding()
            .cardStyle()
            .padding()
        }
        .themedBackground()
        .navigationTitle("Kayıt")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func labeledField(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.subheadline).foregroundStyle(p.textMuted)
            TextField("", text: text)
                .textInputAutocapitalization(.words)
                .themedTextField()
        }
    }

    @ViewBuilder
    private func labeledSecure(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.subheadline).foregroundStyle(p.textMuted)
            SecureField("", text: text).themedTextField()
        }
    }

    private func register() async {
        errorMessage = ""
        let trimmed = email.trimmingCharacters(in: .whitespaces)
        guard trimmed.contains("@"), password.count >= 8 else {
            errorMessage = "Geçerli e-posta ve en az 8 karakter şifre girin"
            return
        }
        guard password == confirmPassword else {
            errorMessage = "Şifreler eşleşmiyor"
            return
        }
        loading = true
        defer { loading = false }
        do {
            let name = fullName.trimmingCharacters(in: .whitespaces)
            try await auth.register(
                email: trimmed,
                password: password,
                fullName: name.isEmpty ? nil : name
            )
            dismiss()
        } catch let err {
            errorMessage = (err as? LocalizedError)?.errorDescription ?? "Kayıt başarısız"
        }
    }
}
