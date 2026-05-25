import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var auth: AuthManager
    @Environment(\.themePalette) private var p

    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage = ""
    @State private var loading = false
    @State private var showRegister = false
    @State private var showForgotPassword = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Giriş yap")
                            .font(.title.bold())
                            .foregroundStyle(p.text)
                        Text("Fişlerinizi yükleyin ve harcama analizlerinizi görün.")
                            .font(.subheadline)
                            .foregroundStyle(p.textMuted)
                    }

                    VStack(spacing: 16) {
                        field("E-posta", text: $email, keyboard: .emailAddress)
                        field("Şifre", text: $password, secure: true)
                        HStack {
                            Spacer()
                            Button("Şifremi unuttum") { showForgotPassword = true }
                                .font(.subheadline)
                                .foregroundStyle(p.primary)
                        }
                    }

                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundStyle(p.destructive)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(p.destructive.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Button(loading ? "Giriş yapılıyor…" : "Giriş yap") {
                        Task { await submit() }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(loading)

                    HStack {
                        Spacer()
                        Text("Hesabınız yok mu?")
                            .foregroundStyle(p.textMuted)
                        Button("Kayıt ol") { showRegister = true }
                            .foregroundStyle(p.primary)
                        Spacer()
                    }
                    .font(.subheadline)
                }
                .padding(24)
                .cardStyle()
                .padding()
            }
            .themedBackground()
            .navigationTitle("Harcama Asistanı")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(p.surface, for: .navigationBar)
            .navigationDestination(isPresented: $showRegister) {
                RegisterView()
            }
            .navigationDestination(isPresented: $showForgotPassword) {
                ForgotPasswordView()
            }
        }
    }

    @ViewBuilder
    private func field(_ label: String, text: Binding<String>, secure: Bool = false, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.subheadline).foregroundStyle(p.textMuted)
            if secure {
                SecureField("", text: text).themedTextField()
            } else {
                TextField("", text: text)
                    .keyboardType(keyboard)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .themedTextField()
            }
        }
    }

    private func submit() async {
        errorMessage = ""
        let trimmedEmail = email.trimmingCharacters(in: .whitespaces)
        guard trimmedEmail.contains("@"), password.count >= 6 else {
            errorMessage = "Geçerli e-posta ve şifre girin"
            return
        }
        loading = true
        defer { loading = false }
        do {
            try await auth.login(email: trimmedEmail, password: password)
        } catch let err {
            errorMessage = (err as? LocalizedError)?.errorDescription ?? "Giriş başarısız"
        }
    }
}
