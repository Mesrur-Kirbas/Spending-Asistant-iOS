import Charts
import SwiftUI

struct CategoryPieChartView: View {
    @Environment(\.themePalette) private var p
    let title: String
    let data: [CategoryStat]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(p.text)
            if data.isEmpty {
                Text("Veri yok").foregroundStyle(p.textMuted).frame(maxWidth: .infinity, minHeight: 180)
            } else {
                Chart(data) { item in
                    SectorMark(
                        angle: .value("Tutar", item.total),
                        innerRadius: .ratio(0.55),
                        angularInset: 1.5
                    )
                    .foregroundStyle(CategoryStyle.chartColors[CategoryStyle.normalize(item.category)] ?? p.primary)
                    .cornerRadius(4)
                }
                .frame(height: 200)
                legend(data: data)
            }
        }
        .cardStyle()
    }

    @ViewBuilder
    private func legend(data: [CategoryStat]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(data.prefix(6)) { item in
                HStack {
                    Circle()
                        .fill(CategoryStyle.chartColors[CategoryStyle.normalize(item.category)] ?? .gray)
                        .frame(width: 8, height: 8)
                    Text(CategoryStyle.normalize(item.category).rawValue)
                        .font(.caption)
                        .foregroundStyle(p.text)
                    Spacer()
                    Text("%\(Int(item.percentage.rounded()))")
                        .font(.caption)
                        .foregroundStyle(p.textMuted)
                }
            }
        }
    }
}

struct CategoryBarChartView: View {
    @Environment(\.themePalette) private var p
    let title: String
    let data: [CategoryStat]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(p.text)
            if data.isEmpty {
                Text("Veri yok").foregroundStyle(p.textMuted).frame(maxWidth: .infinity, minHeight: 180)
            } else {
                Chart(data) { item in
                    BarMark(
                        x: .value("Tutar", item.total),
                        y: .value("Kategori", CategoryStyle.normalize(item.category).rawValue)
                    )
                    .foregroundStyle(CategoryStyle.chartColors[CategoryStyle.normalize(item.category)] ?? p.primary)
                    .cornerRadius(6)
                }
                .frame(height: max(180, CGFloat(data.count) * 36))
            }
        }
        .cardStyle()
    }
}

struct MonthlyTrendChartView: View {
    @Environment(\.themePalette) private var p
    let data: [MonthlyStat]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Son 3 ay trendi")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(p.text)
            Chart(data) { item in
                BarMark(
                    x: .value("Ay", item.label),
                    y: .value("Toplam", item.total)
                )
                .foregroundStyle(p.primary.gradient)
                .cornerRadius(8)
            }
            .frame(height: 220)
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    if let n = value.as(Double.self) {
                        AxisValueLabel { Text(Formatters.money(n)) }
                    }
                }
            }
        }
        .cardStyle()
    }
}
