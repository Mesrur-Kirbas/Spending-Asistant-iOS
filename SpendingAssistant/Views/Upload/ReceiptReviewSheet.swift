import SwiftUI

struct ReceiptReviewSheet: View {
    @Environment(\.themePalette) private var p
    let analysis: ReceiptAnalyzeResult
    let preview: UIImage
    let saving: Bool
    let onConfirm: (ReceiptConfirmPayload) -> Void
    let onClose: () -> Void

    @State private var fields: [String: String] = [:]
    @State private var fieldApproved: Set<String> = []
    @State private var items: [EditableLine] = []
    @State private var itemApproved: Set<String> = []

    private let fieldOrder = [
        "store_name", "tax_id", "spending_category", "date", "time",
        "receipt_no", "tax_price", "total_price",
    ]

    private let fieldLabels: [String: String] = [
        "store_name": "Mağaza",
        "tax_id": "Vergi no",
        "spending_category": "Kategori",
        "date": "Tarih",
        "time": "Saat",
        "receipt_no": "Fiş no",
        "tax_price": "KDV",
        "total_price": "Toplam",
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Image(uiImage: preview)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    Text("Onayladığınız alanlar yeşil işaretlenir. Her kalem için ayrı tik kullanabilirsiniz.")
                        .font(.caption)
                        .foregroundStyle(p.textMuted)

                    ForEach(fieldOrder, id: \.self) { key in
                        fieldCard(key: key)
                    }

                    HStack {
                        Text("Kalemler")
                            .font(.headline)
                            .foregroundStyle(p.text)
                        Spacer()
                        Button {
                            addItem()
                        } label: {
                            Label("Kalem ekle", systemImage: "plus.circle")
                                .font(.caption.weight(.medium))
                        }
                        .foregroundStyle(p.primary)
                    }

                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        itemCard(index: index, item: item)
                    }
                }
                .padding()
            }
            .themedBackground()
            .navigationTitle("Fişi onayla")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Kapat", action: onClose).disabled(saving)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(saving ? "Kaydediliyor…" : "Kaydet") {
                        onConfirm(buildPayload())
                    }
                    .disabled(saving)
                }
            }
            .onAppear { seedFromAnalysis() }
        }
    }

    private func seedFromAnalysis() {
        for key in fieldOrder {
            fields[key] = analysis.fields[key]?.value ?? ""
            if let conf = analysis.fields[key]?.confidence, conf >= 0.85 {
                fieldApproved.insert(key)
            }
        }
        items = analysis.items.map {
            EditableLine(
                name: $0.name ?? "",
                quantity: $0.quantity ?? "",
                price: $0.price ?? "",
                taxRate: $0.taxRate ?? "",
                confidence: $0.confidence
            )
        }
        if items.isEmpty {
            addItem()
        }
        itemApproved = []
        for (index, item) in items.enumerated() {
            autoApproveItemFields(index: index, confidence: item.confidence)
        }
    }

    private func autoApproveItemFields(index: Int, confidence: ReceiptItemConfidence) {
        if confidence.name >= 0.85 { itemApproved.insert(itemKey(index, "name")) }
        if confidence.quantity >= 0.85 { itemApproved.insert(itemKey(index, "quantity")) }
        if confidence.price >= 0.85 { itemApproved.insert(itemKey(index, "price")) }
        if confidence.taxRate >= 0.85 { itemApproved.insert(itemKey(index, "tax_rate")) }
    }

    private func itemKey(_ index: Int, _ field: String) -> String {
        guard index < items.count else { return "\(index)-\(field)" }
        return "\(items[index].id.uuidString)-\(field)"
    }

    private func itemIndex(for id: UUID) -> Int? {
        items.firstIndex { $0.id == id }
    }

    private func isItemFieldApproved(index: Int, field: String) -> Bool {
        itemApproved.contains(itemKey(index, field))
    }

    private func toggleItemField(index: Int, field: String) {
        let key = itemKey(index, field)
        if itemApproved.contains(key) {
            itemApproved.remove(key)
        } else {
            itemApproved.insert(key)
        }
    }

    private func isRowFullyApproved(index: Int) -> Bool {
        ["name", "quantity", "price"].allSatisfy { isItemFieldApproved(index: index, field: $0) }
    }

    private func rowConfidence(_ item: EditableLine) -> Double {
        min(item.confidence.name, item.confidence.quantity, item.confidence.price)
    }

    private func addItem() {
        items.append(
            EditableLine(
                name: "",
                quantity: "",
                price: "",
                taxRate: "",
                confidence: ReceiptItemConfidence(name: 0, quantity: 0, price: 0, taxRate: 0)
            )
        )
    }

    private func removeItem(id: UUID) {
        guard items.count > 1 else { return }
        guard let index = itemIndex(for: id) else { return }
        let prefix = items[index].id.uuidString
        itemApproved = itemApproved.filter { !$0.hasPrefix(prefix) }
        items.removeAll { $0.id == id }
    }

    @ViewBuilder
    private func fieldCard(key: String) -> some View {
        let conf = analysis.fields[key]?.confidence ?? 0
        let approved = fieldApproved.contains(key)
        VStack(alignment: .leading, spacing: 8) {
            fieldHeader(label: fieldLabels[key] ?? key, confidence: conf, approved: approved) {
                toggleFieldApproved(key)
            }
            if key == "spending_category" {
                Picker("", selection: Binding(
                    get: { CategoryStyle.normalize(fields[key]).rawValue },
                    set: { fields[key] = $0 }
                )) {
                    ForEach(SpendingCategory.allCases) { c in
                        Text(c.rawValue).tag(c.rawValue)
                    }
                }
                .pickerStyle(.menu)
                .disabled(approved)
            } else {
                TextField("", text: Binding(
                    get: { fields[key] ?? "" },
                    set: { fields[key] = $0 }
                ))
                .themedTextField()
                .disabled(approved)
            }
        }
        .padding(12)
        .background(approved ? p.accent.opacity(0.1) : p.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(approved ? p.accent.opacity(0.4) : p.border))
    }

    @ViewBuilder
    private func itemCard(index: Int, item: EditableLine) -> some View {
        let rowApproved = isRowFullyApproved(index: index)
        let rowConf = rowConfidence(item)

        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Kalem \(index + 1)")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(p.textMuted)
                Spacer()
                Text(Formatters.confidence(rowConf))
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(rowApproved ? Color(hex: 0x15803D) : p.primary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background((rowApproved ? Color(hex: 0x15803D) : p.primary).opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                if items.count > 1 {
                    Button(role: .destructive) {
                        removeItem(id: item.id)
                    } label: {
                        Image(systemName: "trash")
                            .font(.caption)
                    }
                }
            }

            itemSubfield(index: index, field: "name", label: "Ürün", item: item)
            HStack(spacing: 8) {
                itemSubfield(index: index, field: "quantity", label: "Miktar", item: item)
                itemSubfield(index: index, field: "price", label: "Fiyat", item: item)
            }
            itemSubfield(index: index, field: "tax_rate", label: "KDV %", item: item)
        }
        .padding(12)
        .background(rowApproved ? p.accent.opacity(0.1) : p.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(rowApproved ? p.accent.opacity(0.4) : p.border))
    }

    @ViewBuilder
    private func itemSubfield(index: Int, field: String, label: String, item: EditableLine) -> some View {
        let conf: Double = {
            switch field {
            case "name": return item.confidence.name
            case "quantity": return item.confidence.quantity
            case "price": return item.confidence.price
            default: return item.confidence.taxRate
            }
        }()
        let approved = isItemFieldApproved(index: index, field: field)

        VStack(alignment: .leading, spacing: 6) {
            fieldHeader(label: label, confidence: conf, approved: approved) {
                toggleItemField(index: index, field: field)
            }
            TextField("", text: bindingForItem(index: index, field: field))
                .themedTextField()
                .disabled(approved)
        }
    }

    private func bindingForItem(index: Int, field: String) -> Binding<String> {
        Binding(
            get: {
                guard index < items.count else { return "" }
                switch field {
                case "name": return items[index].name
                case "quantity": return items[index].quantity
                case "price": return items[index].price
                default: return items[index].taxRate
                }
            },
            set: { newValue in
                guard index < items.count else { return }
                switch field {
                case "name": items[index].name = newValue
                case "quantity": items[index].quantity = newValue
                case "price": items[index].price = newValue
                default: items[index].taxRate = newValue
                }
            }
        )
    }

    @ViewBuilder
    private func fieldHeader(label: String, confidence: Double, approved: Bool, onToggle: @escaping () -> Void) -> some View {
        HStack {
            Button(action: onToggle) {
                Image(systemName: approved ? "checkmark.square.fill" : "square")
                    .foregroundStyle(approved ? p.accent : p.textMuted)
            }
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(p.textMuted)
            Spacer()
            Text(Formatters.confidence(confidence))
                .font(.caption2)
                .foregroundStyle(confidence >= 0.85 ? Color(hex: 0x15803D) : p.textMuted)
        }
    }

    private func toggleFieldApproved(_ key: String) {
        if fieldApproved.contains(key) {
            fieldApproved.remove(key)
        } else {
            fieldApproved.insert(key)
        }
    }

    private func buildPayload() -> ReceiptConfirmPayload {
        ReceiptConfirmPayload(
            imagePath: analysis.imagePath,
            storeName: fields["store_name"]?.nilIfEmpty,
            taxId: fields["tax_id"]?.nilIfEmpty,
            spendingCategory: fields["spending_category"]?.nilIfEmpty,
            date: fields["date"]?.nilIfEmpty,
            time: fields["time"]?.nilIfEmpty,
            receiptNo: fields["receipt_no"]?.nilIfEmpty,
            taxPrice: fields["tax_price"]?.nilIfEmpty,
            totalPrice: fields["total_price"]?.nilIfEmpty,
            items: items.map {
                ReceiptLinePayload(
                    name: $0.name.nilIfEmpty,
                    quantity: $0.quantity.nilIfEmpty,
                    price: $0.price.nilIfEmpty,
                    taxRate: $0.taxRate.nilIfEmpty
                )
            },
            rawModelOutput: analysis.rawModelOutput
        )
    }

    struct EditableLine: Identifiable {
        let id = UUID()
        var name: String
        var quantity: String
        var price: String
        var taxRate: String
        var confidence: ReceiptItemConfidence
    }
}

private extension String {
    var nilIfEmpty: String? {
        let t = trimmingCharacters(in: .whitespaces)
        return t.isEmpty ? nil : t
    }
}
