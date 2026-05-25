import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var auth: AuthManager
    @Environment(\.themePalette) private var palette
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem { Label("Özet", systemImage: "chart.pie.fill") }
                .tag(0)

            ReceiptsListView()
                .tabItem { Label("Fişler", systemImage: "doc.text.fill") }
                .tag(1)

            UploadView()
                .tabItem { Label("Yükle", systemImage: "camera.fill") }
                .tag(2)

            ReportsView()
                .tabItem { Label("Raporlar", systemImage: "doc.richtext.fill") }
                .tag(3)

            ChatView()
                .tabItem { Label("Asistan", systemImage: "bubble.left.and.bubble.right.fill") }
                .tag(4)
        }
        .tint(palette.primary)
    }
}

extension View {
    func withAccountToolbar() -> some View {
        toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AccountToolbarButton()
            }
        }
    }
}
