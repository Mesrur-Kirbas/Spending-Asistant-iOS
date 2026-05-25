import Foundation

struct ReceiptFilters: Equatable {
    var search = ""
    var category = ""
    var dateFrom = ""
    var dateTo = ""
    var taxId = ""
    var receiptNo = ""

    static let empty = ReceiptFilters()

    var activeCount: Int {
        [search, category, dateFrom, dateTo, taxId, receiptNo].filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.count
    }
}

enum ReceiptFilterLogic {
    static func filter(_ receipts: [Receipt], with filters: ReceiptFilters) -> [Receipt] {
        receipts.filter { r in
            if !filters.search.trimmingCharacters(in: .whitespaces).isEmpty {
                let q = filters.search.lowercased()
                if !(r.storeName ?? "").lowercased().contains(q) { return false }
            }
            if !filters.category.isEmpty {
                if CategoryStyle.normalize(r.spendingCategory).rawValue != filters.category { return false }
            }
            let dateKey = receiptDateKey(r)
            if !filters.dateFrom.isEmpty, let dateKey, dateKey < filters.dateFrom { return false }
            if !filters.dateTo.isEmpty, let dateKey, dateKey > filters.dateTo { return false }
            if (!filters.dateFrom.isEmpty || !filters.dateTo.isEmpty) && dateKey == nil { return false }
            if !includes(r.taxId, filters.taxId) { return false }
            if !includes(r.receiptNo, filters.receiptNo) { return false }
            return true
        }
    }

    private static func receiptDateKey(_ r: Receipt) -> String? {
        if let d = r.receiptDate { return String(d.prefix(10)) }
        if !r.createdAt.isEmpty { return String(r.createdAt.prefix(10)) }
        return nil
    }

    private static func includes(_ haystack: String?, _ needle: String) -> Bool {
        let n = needle.trimmingCharacters(in: .whitespaces)
        if n.isEmpty { return true }
        return (haystack ?? "").lowercased().contains(n.lowercased())
    }
}
