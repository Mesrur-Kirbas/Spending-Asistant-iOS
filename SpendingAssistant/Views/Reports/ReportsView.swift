import SwiftUI

struct ReportsView: View {
    @Environment(\.themePalette) private var p
    @State private var current: Report?
    @State private var history: [Report] = []
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var loading = true
    @State private var generating = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("AI destekli harcama analizi ve öneriler")
                        .font(.subheadline)
                        .foregroundStyle(p.textMuted)

                    generateForm(p)

                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .foregroundStyle(p.destructive)
                            .padding()
                            .background(p.destructive.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    if let current {
                        reportCard(current, title: "Güncel analiz", p: p)
                    }

                    if history.count > 1 {
                        Text("Geçmiş raporlar")
                            .font(.headline)
                            .foregroundStyle(p.text)
                        ForEach(history.dropFirst()) { report in
                            HStack {
                                Text(reportLabel(report.reportType))
                                Spacer()
                                Text(Formatters.dateString(String(report.generatedAt.prefix(10))))
                                    .font(.caption)
                                    .foregroundStyle(p.textMuted)
                            }
                            .padding()
                            .background(p.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(p.border))
                        }
                    }
                }
                .padding()
            }
            .themedBackground()
            .navigationTitle("Raporlar")
            .withAccountToolbar()
            .task { await load() }
        }
    }

    @ViewBuilder
    private func generateForm(_ p: AppTheme.Palette) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            DatePicker("Başlangıç", selection: $startDate, displayedComponents: .date)
            DatePicker("Bitiş", selection: $endDate, displayedComponents: .date)
            Button(generating ? "Üretiliyor…" : "Rapor üret") {
                Task { await generate() }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(generating)
        }
        .cardStyle()
    }

    @ViewBuilder
    private func reportCard(_ report: Report, title: String, p: AppTheme.Palette) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(p.primary)
                Spacer()
                Text(Formatters.dateTime(report.generatedAt))
                    .font(.caption2)
                    .foregroundStyle(p.textMuted)
            }
            Text(reportLabel(report.reportType))
                .font(.caption)
                .foregroundStyle(p.textMuted)
            Text(report.content)
                .font(.subheadline)
                .foregroundStyle(p.text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .cardStyle()
    }

    private func reportLabel(_ type: String) -> String {
        let parts = type.split(separator: ":")
        if parts.count >= 3 {
            let kind = parts[0] == "monthly" ? "Aylık" : "Özel"
            return "\(kind) · \(parts[1]) – \(parts[2])"
        }
        return type
    }

    private func isoDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    private func load() async {
        loading = true
        defer { loading = false }
        do {
            async let cur = APIClient.shared.currentReport()
            async let list = APIClient.shared.reports()
            current = try await cur
            history = try await list
        } catch let err {
            errorMessage = (err as? LocalizedError)?.errorDescription ?? "Yüklenemedi"
        }
    }

    private func generate() async {
        generating = true
        errorMessage = ""
        defer { generating = false }
        do {
            let report = try await APIClient.shared.generateReport(
                start: isoDate(startDate),
                end: isoDate(endDate)
            )
            current = report
            history.insert(report, at: 0)
        } catch let err as APIClientError {
            if case .http(404, let msg) = err {
                errorMessage = msg
            } else {
                errorMessage = err.errorDescription ?? "Rapor üretilemedi"
            }
        } catch let err {
            errorMessage = (err as? LocalizedError)?.errorDescription ?? "Rapor üretilemedi"
        }
    }
}
