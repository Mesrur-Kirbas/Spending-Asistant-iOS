import SwiftUI

enum SpendingCategory: String, CaseIterable, Identifiable {
    case market = "Market Gıda"
    case restaurant = "Restoran"
    case transport = "Ulaşım"
    case office = "Ofis Teknoloji"
    case other = "Diğer"
    case bills = "Faturalar"

    var id: String { rawValue }
}

enum CategoryStyle {
    static let chartColors: [SpendingCategory: Color] = [
        .market: Color(hex: 0x22C55E),
        .restaurant: Color(hex: 0xE11D48),
        .transport: Color(hex: 0x0284C7),
        .office: Color(hex: 0x14B8A6),
        .other: Color(hex: 0x94A3B8),
        .bills: Color(hex: 0xEC4899),
    ]

    static func normalize(_ category: String?) -> SpendingCategory {
        guard let category, !category.trimmingCharacters(in: .whitespaces).isEmpty else {
            return .other
        }
        let key = normalizeKey(category)
        if let alias = aliases[key] { return alias }
        for cat in SpendingCategory.allCases where normalizeKey(cat.rawValue) == key {
            return cat
        }
        for (alias, canonical) in aliases where key.contains(alias) || alias.contains(key) {
            return canonical
        }
        return .other
    }

    static func badgeBackground(_ category: String?) -> Color {
        chartColors[normalize(category)]?.opacity(0.12) ?? Color.gray.opacity(0.12)
    }

    static func badgeForeground(_ category: String?) -> Color {
        chartColors[normalize(category)] ?? .gray
    }

    private static let aliases: [String: SpendingCategory] = [
        "market gida": .market, "market": .market, "gida": .market, "supermarket": .market,
        "restoran": .restaurant, "restaurant": .restaurant, "yemek": .restaurant,
        "ulasim": .transport, "transport": .transport, "benzin": .transport,
        "ofis teknoloji": .office, "ofis": .office, "teknoloji": .office,
        "faturalar": .bills, "fatura": .bills, "bills": .bills,
        "diger": .other, "other": .other,
    ]

    private static func normalizeKey(_ value: String) -> String {
        value
            .lowercased()
            .replacingOccurrences(of: "ı", with: "i")
            .replacingOccurrences(of: "ğ", with: "g")
            .replacingOccurrences(of: "ü", with: "u")
            .replacingOccurrences(of: "ş", with: "s")
            .replacingOccurrences(of: "ö", with: "o")
            .replacingOccurrences(of: "ç", with: "c")
            .folding(options: .diacriticInsensitive, locale: .current)
            .trimmingCharacters(in: .whitespaces)
    }
}
