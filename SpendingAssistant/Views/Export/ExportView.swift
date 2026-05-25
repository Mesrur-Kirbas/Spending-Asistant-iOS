import SwiftUI

struct ExportView: View {
    @Environment(\.themePalette) private var p
    @State private var period = "month"
    @State private var year = Calendar.current.component(.year, from: Date())
    @State private var month = Calendar.current.component(.month, from: Date())
    @State private var loading = false
    @State private var errorMessage = ""
    @State private var success = ""
    @State private var shareURL: URL?

    private let months = [
        (1, "Ocak"), (2, "Şubat"), (3, "Mart"), (4, "Nisan"),
        (5, "Mayıs"), (6, "Haziran"), (7, "Temmuz"), (8, "Ağustos"),
        (9, "Eylül"), (10, "Ekim"), (11, "Kasım"), (12, "Aralık"),
    ]

    private var years: [Int] {
        let y = Calendar.current.component(.year, from: Date())
        return (0..<6).map { y - $0 }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Aylık veya yıllık harcama verilerinizi CSV olarak indirin.")
                    .font(.subheadline)
                    .foregroundStyle(p.textMuted)

                VStack(alignment: .leading, spacing: 16) {
                    Picker("Dönem", selection: $period) {
                        Text("Aylık").tag("month")
                        Text("Yıllık").tag("year")
                    }
                    .pickerStyle(.segmented)

                    Picker("Yıl", selection: $year) {
                        ForEach(years, id: \.self) { y in
                            Text(String(y)).tag(y)
                        }
                    }

                    if period == "month" {
                        Picker("Ay", selection: $month) {
                            ForEach(months, id: \.0) { m in
                                Text(m.1).tag(m.0)
                            }
                        }
                    }

                    if !errorMessage.isEmpty {
                        Text(errorMessage).font(.subheadline).foregroundStyle(p.destructive)
                    }
                    if !success.isEmpty {
                        Text(success).font(.subheadline).foregroundStyle(Color(hex: 0x15803D))
                    }

                    Button(loading ? "Hazırlanıyor…" : "CSV indir") {
                        Task { await exportCSV() }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(loading)
                }
                .cardStyle()
            }
            .padding()
        }
        .themedBackground()
        .navigationTitle("Dışa aktar")
        .sheet(isPresented: Binding(
            get: { shareURL != nil },
            set: { if !$0 { shareURL = nil } }
        )) {
            if let shareURL {
                ShareSheet(items: [shareURL])
            }
        }
    }

    private func exportCSV() async {
        loading = true
        errorMessage = ""
        success = ""
        defer { loading = false }
        do {
            let (data, filename) = try await APIClient.shared.exportCSV(
                period: period,
                year: year,
                month: period == "month" ? month : nil
            )
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
            try data.write(to: url)
            shareURL = url
            success = "CSV dosyası hazır — paylaşım ekranından kaydedin."
        } catch let err {
            errorMessage = (err as? LocalizedError)?.errorDescription ?? "Dışa aktarma başarısız"
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
