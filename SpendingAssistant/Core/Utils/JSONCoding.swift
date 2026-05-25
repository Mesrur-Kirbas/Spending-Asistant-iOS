import Foundation

enum JSONCoding {
    static func makeDecoder() -> JSONDecoder {
        // Modellerde CodingKeys ile "snake_case" anahtarlar tanımlı;
        // convertFromSnakeCase açıkken eşleşme bozulur ve "Yanıt işlenemedi" oluşur.
        JSONDecoder()
    }

    static func decodeFlexibleString<Key: CodingKey>(from container: KeyedDecodingContainer<Key>, forKey key: Key) throws -> String? {
        if container.contains(key), (try? container.decodeNil(forKey: key)) == true {
            return nil
        }
        if let value = try? container.decode(String.self, forKey: key) {
            return value
        }
        if let value = try? container.decode(Double.self, forKey: key) {
            return formatNumber(value)
        }
        if let value = try? container.decode(Int.self, forKey: key) {
            return String(value)
        }
        return nil
    }

    static func decodeFlexibleInt<Key: CodingKey>(from container: KeyedDecodingContainer<Key>, forKey key: Key) throws -> Int? {
        if container.contains(key), (try? container.decodeNil(forKey: key)) == true {
            return nil
        }
        if let value = try? container.decode(Int.self, forKey: key) {
            return value
        }
        if let value = try? container.decode(Double.self, forKey: key) {
            return Int(value.rounded())
        }
        if let value = try? container.decode(String.self, forKey: key), let int = Int(value) {
            return int
        }
        return nil
    }

    static func decodeUUIDString<Key: CodingKey>(from container: KeyedDecodingContainer<Key>, forKey key: Key) throws -> String {
        if let value = try? container.decode(String.self, forKey: key) {
            return value
        }
        if let value = try? container.decode(UUID.self, forKey: key) {
            return value.uuidString
        }
        throw DecodingError.dataCorruptedError(forKey: key, in: container, debugDescription: "Geçersiz UUID")
    }

    static func decodeISOString<Key: CodingKey>(from container: KeyedDecodingContainer<Key>, forKey key: Key) throws -> String? {
        if let value = try decodeFlexibleString(from: container, forKey: key) {
            return value
        }
        if let date = try? container.decode(Date.self, forKey: key) {
            return ISO8601DateFormatter().string(from: date)
        }
        return nil
    }

    private static func formatNumber(_ value: Double) -> String {
        if value.rounded() == value {
            return String(Int(value))
        }
        return String(value)
    }
}
