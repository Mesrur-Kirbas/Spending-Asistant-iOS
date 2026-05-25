import Foundation
import UIKit

@MainActor
final class APIClient: ObservableObject {
    static let shared = APIClient()

    @Published var baseURL: String {
        didSet { UserDefaults.standard.set(baseURL, forKey: "api_base_url") }
    }

    var tokenProvider: () -> String?

    private let session: URLSession
    private let decoder: JSONDecoder

    init() {
        let saved = UserDefaults.standard.string(forKey: "api_base_url")
        baseURL = saved ?? "http://192.168.1.87:8000"
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 120
        session = URLSession(configuration: config)
        decoder = JSONCoding.makeDecoder()
        tokenProvider = { KeychainHelper.readToken() }
    }

    private func url(path: String) throws -> URL {
        let trimmed = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard let url = URL(string: "\(trimmed)\(path)") else {
            throw APIClientError.invalidURL
        }
        return url
    }

    private func request<T: Decodable>(
        path: String,
        method: String = "GET",
        body: Data? = nil,
        contentType: String? = "application/json",
        isMultipart: Bool = false
    ) async throws -> T {
        var req = URLRequest(url: try url(path: path))
        req.httpMethod = method
        if let token = tokenProvider() {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body {
            req.httpBody = body
            if !isMultipart, let contentType {
                req.setValue(contentType, forHTTPHeaderField: "Content-Type")
            }
        }
        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse else {
            throw APIClientError.http(0, "Bir hata oluştu")
        }
        if http.statusCode == 204 {
            if T.self == EmptyResponse.self {
                return EmptyResponse() as! T
            }
            throw APIClientError.http(204, "Boş yanıt")
        }
        guard (200...299).contains(http.statusCode) else {
            let message = parseError(data) ?? "Bir hata oluştu"
            throw APIClientError.http(http.statusCode, message)
        }
        do {
            return try decoder.decode(T.self, from: data)
        } catch let err {
            let detail = (err as? DecodingError).map(describeDecodingError) ?? err.localizedDescription
            #if DEBUG
            print("API decode error [\(path)]:", detail)
            #endif
            throw APIClientError.decoding(detail)
        }
    }

    private func parseError(_ data: Data) -> String? {
        guard let err = try? decoder.decode(APIErrorDetail.self, from: data) else { return nil }
        return err.detail?.message
    }

    // MARK: - Auth

    func register(email: String, password: String, fullName: String?) async throws -> User {
        struct Body: Encodable {
            let email, password: String
            let full_name: String?
        }
        let body = try JSONEncoder().encode(Body(email: email, password: password, full_name: fullName))
        return try await request(path: "/auth/register", method: "POST", body: body)
    }

    func login(email: String, password: String) async throws -> TokenResponse {
        var components = URLComponents()
        components.queryItems = [
            URLQueryItem(name: "username", value: email),
            URLQueryItem(name: "password", value: password),
        ]
        let body = components.percentEncodedQuery?.data(using: .utf8)
        return try await request(
            path: "/auth/login",
            method: "POST",
            body: body,
            contentType: "application/x-www-form-urlencoded"
        )
    }

    func me() async throws -> User {
        try await request(path: "/auth/me")
    }

    func updateProfile(email: String, fullName: String?) async throws -> User {
        struct Body: Encodable {
            let email: String
            let full_name: String?
        }
        let body = try JSONEncoder().encode(Body(email: email, full_name: fullName))
        return try await request(path: "/auth/me", method: "PATCH", body: body)
    }

    func resetPassword(email: String, newPassword: String) async throws -> MessageResponse {
        struct Body: Encodable {
            let email, new_password: String
        }
        let body = try JSONEncoder().encode(Body(email: email, new_password: newPassword))
        return try await request(path: "/auth/forgot-password", method: "POST", body: body)
    }

    func changePassword(current: String, new: String) async throws -> MessageResponse {
        struct Body: Encodable {
            let current_password, new_password: String
        }
        let body = try JSONEncoder().encode(Body(current_password: current, new_password: new))
        return try await request(path: "/auth/password", method: "PATCH", body: body)
    }

    // MARK: - Receipts

    func receipts() async throws -> [Receipt] {
        try await request(path: "/receipts/")
    }

    func receipt(id: String) async throws -> Receipt {
        try await request(path: "/receipts/\(id)")
    }

    func updateReceipt(id: String, payload: ReceiptUpdatePayload) async throws -> Receipt {
        let body = try JSONEncoder().encode(payload)
        return try await request(path: "/receipts/\(id)", method: "PATCH", body: body)
    }

    func deleteReceipt(id: String) async throws -> MessageResponse {
        try await request(path: "/receipts/\(id)", method: "DELETE")
    }

    func analyzeReceipt(imageData: Data, filename: String, mimeType: String) async throws -> ReceiptAnalyzeResult {
        let boundary = UUID().uuidString
        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(filename)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

        var req = URLRequest(url: try url(path: "/analyze-receipt/"))
        req.httpMethod = "POST"
        req.timeoutInterval = 300
        if let token = tokenProvider() {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        req.httpBody = body

        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw APIClientError.http((response as? HTTPURLResponse)?.statusCode ?? 0, parseError(data) ?? "Analiz başarısız")
        }
        do {
            return try decoder.decode(ReceiptAnalyzeResult.self, from: data)
        } catch let err {
            let detail = (err as? DecodingError).map(describeDecodingError) ?? err.localizedDescription
            throw APIClientError.decoding(detail)
        }
    }

    func confirmReceipt(_ payload: ReceiptConfirmPayload) async throws -> ReceiptConfirmResponse {
        let body = try JSONEncoder().encode(payload)
        return try await request(path: "/confirm-receipt/", method: "POST", body: body)
    }

    // MARK: - Reports & Stats

    func dashboardStats() async throws -> DashboardStats {
        try await request(path: "/stats/dashboard")
    }

    func currentReport() async throws -> Report {
        try await request(path: "/reports/current")
    }

    func reports() async throws -> [Report] {
        try await request(path: "/reports/")
    }

    func generateReport(start: String, end: String) async throws -> Report {
        let body = try JSONEncoder().encode(GenerateReportBody(startDate: start, endDate: end))
        return try await request(path: "/reports/generate", method: "POST", body: body)
    }

    func chat(messages: [ChatMessage]) async throws -> ChatResponse {
        let body = try JSONEncoder().encode(ChatRequest(messages: messages))
        return try await request(path: "/chat/", method: "POST", body: body)
    }

    // MARK: - Export

    func exportCSV(period: String, year: Int, month: Int?) async throws -> (Data, String) {
        var items = [
            URLQueryItem(name: "period", value: period),
            URLQueryItem(name: "year", value: String(year)),
        ]
        if period == "month", let month {
            items.append(URLQueryItem(name: "month", value: String(month)))
        }
        var components = URLComponents()
        components.queryItems = items
        let qs = components.percentEncodedQuery.map { "?\($0)" } ?? ""

        var req = URLRequest(url: try url(path: "/export/\(qs)"))
        if let token = tokenProvider() {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw APIClientError.http((response as? HTTPURLResponse)?.statusCode ?? 0, parseError(data) ?? "Dışa aktarma başarısız")
        }
        let filename = http.value(forHTTPHeaderField: "X-Export-Filename")
            ?? parseContentDisposition(http.value(forHTTPHeaderField: "Content-Disposition"))
            ?? "harcama_export.csv"
        return (data, filename)
    }

    private func parseContentDisposition(_ value: String?) -> String? {
        guard let value else { return nil }
        if let range = value.range(of: "filename=") {
            var name = String(value[range.upperBound...])
            name = name.trimmingCharacters(in: CharacterSet(charactersIn: "\"'; "))
            return name
        }
        return nil
    }
}

private struct EmptyResponse: Decodable {
    init() {}
}

private func describeDecodingError(_ error: DecodingError) -> String {
    switch error {
    case .keyNotFound(let key, let context):
        return "Eksik alan: \(key.stringValue) — \(context.debugDescription)"
    case .typeMismatch(let type, let context):
        return "Tip uyuşmazlığı: \(type) — \(context.codingPath.map(\.stringValue).joined(separator: "."))"
    case .valueNotFound(let type, let context):
        return "Boş değer: \(type) — \(context.codingPath.map(\.stringValue).joined(separator: "."))"
    case .dataCorrupted(let context):
        return context.debugDescription
    @unknown default:
        return error.localizedDescription
    }
}
