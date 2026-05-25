import Foundation

enum Formatters {
    private static let money: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = "TRY"
        f.locale = Locale(identifier: "tr_TR")
        f.maximumFractionDigits = 0
        return f
    }()

    private static let date: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "tr_TR")
        return f
    }()

    static func money(_ value: String?) -> String {
        guard let value, let n = Double(value) else { return "—" }
        return money(n)
    }

    static func money(_ value: Double?) -> String {
        guard let value, !value.isNaN else { return "—" }
        return money.string(from: NSNumber(value: value)) ?? "—"
    }

    static func percent(_ value: Double?) -> String {
        guard let value, !value.isNaN else { return "—" }
        let sign = value > 0 ? "+" : ""
        return "\(sign)\(Int(value.rounded()))%"
    }

    static func dateString(_ iso: String?) -> String {
        guard let iso else { return "—" }
        let parsers = ["yyyy-MM-dd", "yyyy-MM-dd'T'HH:mm:ss", "yyyy-MM-dd'T'HH:mm:ssZ"]
        for format in parsers {
            date.dateFormat = format
            if let d = date.date(from: iso) {
                date.dateStyle = .medium
                date.timeStyle = .none
                return date.string(from: d)
            }
        }
        return iso
    }

    static func dateTime(_ iso: String?) -> String {
        guard let iso else { return "—" }
        date.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        if let d = date.date(from: iso) ?? ISO8601DateFormatter().date(from: iso) {
            date.dateStyle = .medium
            date.timeStyle = .short
            return date.string(from: d)
        }
        return Formatters.dateString(iso)
    }

    static func confidence(_ value: Double) -> String {
        "\(Int((value * 100).rounded()))%"
    }
}
