import SwiftUI

struct AccountMenuSheet: View {
    @EnvironmentObject private var auth: AuthManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.themePalette) private var p

    var body: some View {
        NavigationStack {
            List {
                if let user = auth.user {
                    Section {
                        HStack(spacing: 12) {
                            UserAvatar(name: displayName(user), size: 44)
                            VStack(alignment: .leading) {
                                Text(displayName(user)).font(.headline)
                                Text(user.email).font(.caption).foregroundStyle(p.textMuted)
                            }
                        }
                    }
                }
                Section("Hesap") {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Label("Hesap ayarları", systemImage: "gearshape")
                    }
                    NavigationLink {
                        ExportView()
                    } label: {
                        Label("Verileri dışa aktar", systemImage: "square.and.arrow.down")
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
                Section {
                    Button(role: .destructive) {
                        auth.logout()
                        dismiss()
                    } label: {
                        Label("Çıkış yap", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(p.background)
            .navigationTitle("Hesabım")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kapat") { dismiss() }
                }
            }
        }
    }

    private func displayName(_ user: User) -> String {
        if let name = user.fullName?.trimmingCharacters(in: .whitespaces), !name.isEmpty {
            return name
        }
        return user.email.split(separator: "@").first.map(String.init) ?? "Kullanıcı"
    }
}

struct AccountToolbarButton: View {
    @EnvironmentObject private var auth: AuthManager
    @State private var showMenu = false

    var body: some View {
        Button {
            showMenu = true
        } label: {
            if let user = auth.user {
                UserAvatar(name: displayName(user), size: 34)
            } else {
                Image(systemName: "person.circle.fill")
                    .font(.title2)
            }
        }
        .accessibilityLabel("Hesap menüsü")
        .sheet(isPresented: $showMenu) {
            AccountMenuSheet()
        }
    }

    private func displayName(_ user: User) -> String {
        if let name = user.fullName?.trimmingCharacters(in: .whitespaces), !name.isEmpty {
            return name
        }
        return user.email.split(separator: "@").first.map(String.init) ?? "K"
    }
}
