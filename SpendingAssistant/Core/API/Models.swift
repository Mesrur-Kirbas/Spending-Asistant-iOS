import Foundation

struct User: Decodable, Identifiable, Equatable {
    let id: String
    let email: String
    let fullName: String?
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, email
        case fullName = "full_name"
        case createdAt = "created_at"
    }

    init(id: String, email: String, fullName: String?, createdAt: String) {
        self.id = id
        self.email = email
        self.fullName = fullName
        self.createdAt = createdAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try JSONCoding.decodeUUIDString(from: c, forKey: .id)
        email = try c.decode(String.self, forKey: .email)
        fullName = try c.decodeIfPresent(String.self, forKey: .fullName)
        createdAt = try JSONCoding.decodeISOString(from: c, forKey: .createdAt) ?? ""
    }
}

struct TokenResponse: Codable {
    let accessToken: String
    let tokenType: String

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
    }
}

struct ReceiptItem: Decodable, Identifiable, Equatable {
    var id: String { "\(name ?? "")-\(price ?? "")" }
    let name: String?
    let quantity: Double?
    let price: String?
    let taxRate: String?

    enum CodingKeys: String, CodingKey {
        case name, quantity, price
        case taxRate = "tax_rate"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decodeIfPresent(String.self, forKey: .name)
        if let q = try JSONCoding.decodeFlexibleInt(from: c, forKey: .quantity) {
            quantity = Double(q)
        } else {
            quantity = try? c.decode(Double.self, forKey: .quantity)
        }
        price = try JSONCoding.decodeFlexibleString(from: c, forKey: .price)
        taxRate = try JSONCoding.decodeFlexibleString(from: c, forKey: .taxRate)
    }
}

struct Receipt: Decodable, Identifiable, Equatable {
    let id: String
    let userId: String
    var storeName: String?
    var taxId: String?
    var spendingCategory: String?
    var receiptDate: String?
    var receiptTime: String?
    var receiptNo: String?
    var taxPrice: String?
    var totalPrice: String?
    let imagePath: String?
    let createdAt: String
    var items: [ReceiptItem]

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case storeName = "store_name"
        case taxId = "tax_id"
        case spendingCategory = "spending_category"
        case receiptDate = "receipt_date"
        case receiptTime = "receipt_time"
        case receiptNo = "receipt_no"
        case taxPrice = "tax_price"
        case totalPrice = "total_price"
        case imagePath = "image_path"
        case createdAt = "created_at"
        case items
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try JSONCoding.decodeUUIDString(from: c, forKey: .id)
        userId = try JSONCoding.decodeUUIDString(from: c, forKey: .userId)
        storeName = try c.decodeIfPresent(String.self, forKey: .storeName)
        taxId = try c.decodeIfPresent(String.self, forKey: .taxId)
        spendingCategory = try c.decodeIfPresent(String.self, forKey: .spendingCategory)
        receiptDate = try JSONCoding.decodeISOString(from: c, forKey: .receiptDate)
        receiptTime = try JSONCoding.decodeISOString(from: c, forKey: .receiptTime)
        receiptNo = try c.decodeIfPresent(String.self, forKey: .receiptNo)
        taxPrice = try JSONCoding.decodeFlexibleString(from: c, forKey: .taxPrice)
        totalPrice = try JSONCoding.decodeFlexibleString(from: c, forKey: .totalPrice)
        imagePath = try c.decodeIfPresent(String.self, forKey: .imagePath)
        createdAt = try JSONCoding.decodeISOString(from: c, forKey: .createdAt) ?? ""
        items = try c.decodeIfPresent([ReceiptItem].self, forKey: .items) ?? []
    }
}

struct FieldWithConfidence: Codable {
    let value: String?
    let confidence: Double
}

struct ReceiptItemConfidence: Codable {
    let name: Double
    let quantity: Double
    let price: Double
    let taxRate: Double

    enum CodingKeys: String, CodingKey {
        case name, quantity, price
        case taxRate = "tax_rate"
    }
}

struct AnalyzedReceiptItem: Codable, Identifiable {
    var id: String { name ?? UUID().uuidString }
    let name: String?
    let quantity: String?
    let price: String?
    let taxRate: String?
    let confidence: ReceiptItemConfidence

    enum CodingKeys: String, CodingKey {
        case name, quantity, price
        case taxRate = "tax_rate"
        case confidence
    }
}

struct ReceiptAnalyzeResult: Codable {
    let fields: [String: FieldWithConfidence]
    let items: [AnalyzedReceiptItem]
    let rawModelOutput: String
    let imagePath: String

    enum CodingKeys: String, CodingKey {
        case fields, items
        case rawModelOutput = "raw_model_output"
        case imagePath = "image_path"
    }
}

struct ReceiptLinePayload: Codable {
    var name: String?
    var quantity: String?
    var price: String?
    var taxRate: String?

    enum CodingKeys: String, CodingKey {
        case name, quantity, price
        case taxRate = "tax_rate"
    }
}

struct ReceiptConfirmPayload: Codable {
    let imagePath: String
    var storeName: String?
    var taxId: String?
    var spendingCategory: String?
    var date: String?
    var time: String?
    var receiptNo: String?
    var taxPrice: String?
    var totalPrice: String?
    var items: [ReceiptLinePayload]
    let rawModelOutput: String

    enum CodingKeys: String, CodingKey {
        case imagePath = "image_path"
        case storeName = "store_name"
        case taxId = "tax_id"
        case spendingCategory = "spending_category"
        case date, time
        case receiptNo = "receipt_no"
        case taxPrice = "tax_price"
        case totalPrice = "total_price"
        case items
        case rawModelOutput = "raw_model_output"
    }
}

struct ReceiptUpdatePayload: Codable {
    var storeName: String?
    var taxId: String?
    var spendingCategory: String?
    var date: String?
    var time: String?
    var receiptNo: String?
    var taxPrice: String?
    var totalPrice: String?
    var items: [ReceiptLinePayload]

    enum CodingKeys: String, CodingKey {
        case storeName = "store_name"
        case taxId = "tax_id"
        case spendingCategory = "spending_category"
        case date, time
        case receiptNo = "receipt_no"
        case taxPrice = "tax_price"
        case totalPrice = "total_price"
        case items
    }
}

struct ReceiptConfirmResponse: Codable {
    let receiptId: String
    let durum: String

    enum CodingKeys: String, CodingKey {
        case receiptId = "receipt_id"
        case durum
    }
}

struct MessageResponse: Codable {
    let mesaj: String
}

struct Report: Decodable, Identifiable {
    let id: String
    let userId: String
    let receiptId: String?
    let reportType: String
    let content: String
    let generatedAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case receiptId = "receipt_id"
        case reportType = "report_type"
        case content
        case generatedAt = "generated_at"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try JSONCoding.decodeUUIDString(from: c, forKey: .id)
        userId = try JSONCoding.decodeUUIDString(from: c, forKey: .userId)
        if c.contains(.receiptId), (try? c.decodeNil(forKey: .receiptId)) == false {
            receiptId = try? JSONCoding.decodeUUIDString(from: c, forKey: .receiptId)
        } else {
            receiptId = nil
        }
        reportType = try c.decode(String.self, forKey: .reportType)
        content = try c.decode(String.self, forKey: .content)
        generatedAt = try JSONCoding.decodeISOString(from: c, forKey: .generatedAt) ?? ""
    }
}

struct ChatMessage: Codable, Equatable {
    let role: String
    let content: String
}

struct ChatRequest: Codable {
    let messages: [ChatMessage]
}

struct ChatResponse: Codable {
    let message: String
}

struct CategoryStat: Codable, Identifiable {
    var id: String { category }
    let category: String
    let total: Double
    let count: Int
    let percentage: Double
}

struct MonthlyStat: Codable, Identifiable {
    var id: String { "\(year)-\(month)" }
    let year: Int
    let month: Int
    let label: String
    let total: Double
    let receiptCount: Int
    let changePercent: Double?

    enum CodingKeys: String, CodingKey {
        case year, month, label, total
        case receiptCount = "receipt_count"
        case changePercent = "change_percent"
    }
}

struct PeriodSummary: Codable {
    let total: Double
    let receiptCount: Int
    let averagePerReceipt: Double
    let topCategory: String?
    let topStore: String?

    enum CodingKeys: String, CodingKey {
        case total
        case receiptCount = "receipt_count"
        case averagePerReceipt = "average_per_receipt"
        case topCategory = "top_category"
        case topStore = "top_store"
    }
}

struct DashboardStats: Codable {
    let monthLabel: String
    let currentMonth: PeriodSummary
    let previousMonth: PeriodSummary
    let monthOverMonthChangePercent: Double?
    let last3Months: [MonthlyStat]
    let categoryBreakdownMonth: [CategoryStat]
    let categoryBreakdown90Days: [CategoryStat]
    let insights: [String]

    enum CodingKeys: String, CodingKey {
        case monthLabel = "month_label"
        case currentMonth = "current_month"
        case previousMonth = "previous_month"
        case monthOverMonthChangePercent = "month_over_month_change_percent"
        case last3Months = "last_3_months"
        case categoryBreakdownMonth = "category_breakdown_month"
        case categoryBreakdown90Days = "category_breakdown_90_days"
        case insights
    }
}

struct GenerateReportBody: Codable {
    let startDate: String
    let endDate: String

    enum CodingKeys: String, CodingKey {
        case startDate = "start_date"
        case endDate = "end_date"
    }
}

struct APIErrorDetail: Decodable {
    let detail: APIErrorValue?
}

enum APIErrorValue: Decodable {
    case string(String)
    case array([ValidationError])

    struct ValidationError: Decodable {
        let msg: String?
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let s = try? container.decode(String.self) {
            self = .string(s)
        } else if let arr = try? container.decode([ValidationError].self) {
            self = .array(arr)
        } else {
            self = .string("Bir hata oluştu")
        }
    }

    var message: String {
        switch self {
        case .string(let s): return s
        case .array(let arr):
            return arr.compactMap(\.msg).joined(separator: ", ")
        }
    }
}

enum APIClientError: LocalizedError {
    case invalidURL
    case http(Int, String)
    case decoding(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Geçersiz API adresi"
        case .http(_, let msg): return msg
        case .decoding(let detail):
            #if DEBUG
            return "Yanıt işlenemedi: \(detail)"
            #else
            return "Yanıt işlenemedi"
            #endif
        }
    }
}
