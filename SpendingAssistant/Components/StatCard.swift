import SwiftUI

struct StatCard: View {
    @Environment(\.themePalette) private var p
    let label: String
    let value: String
    var trend: Double? = nil
    var hint: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(p.textMuted)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(value)
                .font(.title2.bold())
                .foregroundStyle(p.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            if let hint {
                Text(hint)
                    .font(.caption2)
                    .foregroundStyle(p.textMuted)
                    .lineLimit(2)
            }

            if let trend {
                Text("Geçen aya göre \(Formatters.percent(trend))")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(trend >= 0 ? Color(hex: 0xDC2626) : Color(hex: 0x15803D))
            }
        }
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
        .cardStyle()
    }
}
