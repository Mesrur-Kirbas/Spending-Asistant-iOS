import SwiftUI

struct DashboardView: View {
    @Environment(\.themePalette) private var p
    @State private var stats: DashboardStats?
    @State private var loading = true
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            Group {
                if loading {
                    ProgressView("Özet yükleniyor…")
                } else if !errorMessage.isEmpty || stats == nil {
                    Text(errorMessage.isEmpty ? "Veri alınamadı" : errorMessage)
                        .foregroundStyle(p.destructive)
                        .padding()
                } else if let stats {
                    content(stats)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .themedBackground()
            .navigationTitle("Özet")
            .withAccountToolbar()
            .task { await load() }
            .refreshable { await load() }
        }
    }

    @ViewBuilder
    private func content(_ stats: DashboardStats) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(stats.monthLabel)
                        .font(.subheadline)
                        .foregroundStyle(p.textMuted)
                    Text("Harcama panosu")
                        .font(.caption)
                        .foregroundStyle(p.textMuted)
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    StatCard(
                        label: "Bu ay toplam",
                        value: Formatters.money(stats.currentMonth.total),
                        trend: stats.monthOverMonthChangePercent
                    )
                    StatCard(
                        label: "Fiş sayısı",
                        value: "\(stats.currentMonth.receiptCount)",
                        hint: "Geçen ay: \(stats.previousMonth.receiptCount)"
                    )
                    StatCard(
                        label: "Fiş başına ortalama",
                        value: Formatters.money(stats.currentMonth.averagePerReceipt)
                    )
                    StatCard(
                        label: "Geçen ay toplam",
                        value: Formatters.money(stats.previousMonth.total),
                        hint: "Karşılaştırma için"
                    )
                }

                if !stats.insights.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Öne çıkanlar")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(p.primary)
                        ForEach(Array(stats.insights.enumerated()), id: \.offset) { _, text in
                            HStack(alignment: .top, spacing: 8) {
                                Text("•").foregroundStyle(p.primary)
                                Text(text).font(.subheadline).foregroundStyle(p.text)
                            }
                        }
                    }
                    .padding()
                    .background(p.primarySoft.opacity(0.4))
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius))
                    .overlay(RoundedRectangle(cornerRadius: AppTheme.cardRadius).stroke(p.primary.opacity(0.2)))
                }

                CategoryPieChartView(
                    title: "\(stats.monthLabel) — kategori dağılımı",
                    data: stats.categoryBreakdownMonth
                )
                CategoryBarChartView(
                    title: "Son 90 gün — kategori karşılaştırması",
                    data: stats.categoryBreakdown90Days
                )
                MonthlyTrendChartView(data: stats.last3Months)

                if stats.currentMonth.topCategory != nil || stats.currentMonth.topStore != nil {
                    HStack(alignment: .top, spacing: 12) {
                        if let cat = stats.currentMonth.topCategory {
                            highlightCard(title: "Bu ay önde gelen kategori") {
                                CategoryBadge(category: cat)
                            }
                        }
                        if let store = stats.currentMonth.topStore {
                            highlightCard(title: "En çok harcanan mağaza") {
                                Text(store)
                                    .font(.headline)
                                    .foregroundStyle(p.text)
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.8)
                            }
                        }
                    }
                }

                if !stats.categoryBreakdownMonth.isEmpty {
                    categoryTable(stats.categoryBreakdownMonth, p: p)
                }
            }
            .padding()
        }
    }

    @ViewBuilder
    private func highlightCard<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(p.textMuted)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            content()
        }
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
        .cardStyle()
    }

    @ViewBuilder
    private func categoryTable(_ rows: [CategoryStat], p: AppTheme.Palette) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Bu ay kategori detayı")
                .font(.headline)
                .foregroundStyle(p.text)
            VStack(spacing: 0) {
                HStack {
                    Text("Kategori").frame(maxWidth: .infinity, alignment: .leading)
                    Text("Tutar")
                    Text("Fiş")
                    Text("Pay")
                }
                .font(.caption.weight(.medium))
                .foregroundStyle(p.textMuted)
                .padding()
                .background(p.primarySoft.opacity(0.5))

                ForEach(rows) { row in
                    HStack {
                        CategoryBadge(category: row.category)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(Formatters.money(row.total))
                            .font(.subheadline.weight(.medium))
                        Text("\(row.count)")
                        Text("%\(Int(row.percentage.rounded()))")
                    }
                    .font(.caption)
                    .foregroundStyle(p.text)
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                    Divider()
                }
            }
            .background(p.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: AppTheme.cardRadius).stroke(p.border))
        }
    }

    private func load() async {
        loading = true
        errorMessage = ""
        defer { loading = false }
        do {
            stats = try await APIClient.shared.dashboardStats()
        } catch let err {
            errorMessage = (err as? LocalizedError)?.errorDescription ?? "Yüklenemedi"
        }
    }
}
