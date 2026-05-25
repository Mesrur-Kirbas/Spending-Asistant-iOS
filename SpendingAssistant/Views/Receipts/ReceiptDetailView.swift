import SwiftUI

struct ReceiptDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.themePalette) private var p

    let receiptId: String

    @State private var receipt: Receipt?
    @State private var editing = false
    @State private var form = ReceiptFormState.empty
    @State private var loading = true
    @State private var saving = false
    @State private var errorMessage = ""

    var body: some View {
        Group {
            if loading {
                ProgressView()
            } else if let receipt {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        header(receipt, p: p)
                        if let path = receipt.imagePath, let url = URL(string: path) {
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .success(let image):
                                    image
                                        .resizable()
                                        .scaledToFit()
                                        .frame(maxHeight: 320)
                                        .frame(maxWidth: .infinity)
                                case .failure:
                                    Text("Görsel yüklenemedi")
                                        .font(.caption)
                                        .foregroundStyle(p.textMuted)
                                default:
                                    ProgressView()
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .cardStyle()
                        }
                        if editing {
                            editForm(p)
                        } else {
                            readOnly(receipt, p: p)
                        }
                        itemsSection(receipt, p: p)
                    }
                    .padding()
                }
            } else {
                Text(errorMessage.isEmpty ? "Fiş bulunamadı" : errorMessage)
                    .foregroundStyle(p.destructive)
                    .padding()
            }
        }
        .themedBackground()
        .navigationTitle(receipt?.storeName ?? "Fiş detayı")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarContent }
        .task { await load() }
        .alert("Fiş silinsin mi?", isPresented: $showDeleteConfirm) {
            Button("Sil", role: .destructive) { Task { await deleteReceipt() } }
            Button("İptal", role: .cancel) {}
        }
    }

    @State private var showDeleteConfirm = false

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            if editing {
                Button("İptal") {
                    if let r = receipt { form = ReceiptFormState.from(r) }
                    editing = false
                }
                Button(saving ? "…" : "Kaydet") {
                    Task { await save() }
                }
                .disabled(saving)
            } else {
                Button("Düzenle") { editing = true }
                Button(role: .destructive) { showDeleteConfirm = true } label: {
                    Image(systemName: "trash")
                }
            }
        }
    }

    private func header(_ receipt: Receipt, p: AppTheme.Palette) -> some View {
        HStack {
            CategoryBadge(category: receipt.spendingCategory)
            Spacer()
            Text(Formatters.money(receipt.totalPrice))
                .font(.title2.bold())
                .foregroundStyle(p.primary)
        }
    }

    private func readOnly(_ receipt: Receipt, p: AppTheme.Palette) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            detailRow("Mağaza", receipt.storeName, p)
            detailRow("Vergi no", receipt.taxId, p)
            detailRow("Tarih", Formatters.dateString(receipt.receiptDate), p)
            detailRow("Saat", receipt.receiptTime, p)
            detailRow("Fiş no", receipt.receiptNo, p)
            detailRow("KDV", Formatters.money(receipt.taxPrice), p)
        }
        .cardStyle()
    }

    @ViewBuilder
    private func editForm(_ p: AppTheme.Palette) -> some View {
        VStack(spacing: 12) {
            formField("Mağaza", text: $form.storeName)
            formField("Vergi no", text: $form.taxId)
            Picker("Kategori", selection: $form.category) {
                ForEach(SpendingCategory.allCases) { c in
                    Text(c.rawValue).tag(c.rawValue)
                }
            }
            formField("Tarih", text: $form.date)
            formField("Saat", text: $form.time)
            formField("Fiş no", text: $form.receiptNo)
            formField("KDV", text: $form.taxPrice)
            formField("Toplam", text: $form.totalPrice)
        }
        .cardStyle()
    }

    @ViewBuilder
    private func itemsSection(_ receipt: Receipt, p: AppTheme.Palette) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Kalemler").font(.headline).foregroundStyle(p.text)
                if editing {
                    Button("Kalem ekle") {
                        form.items.append(.empty)
                    }
                    .font(.caption)
                    .foregroundStyle(p.primary)
                }
            }
            if editing {
                ForEach(Array(form.items.enumerated()), id: \.offset) { index, _ in
                    itemEditor(index: index, p: p)
                }
            } else {
                ForEach(Array(receipt.items.enumerated()), id: \.offset) { _, item in
                    itemReadOnly(item, p: p)
                }
            }
        }
    }

    @ViewBuilder
    private func itemEditor(index: Int, p: AppTheme.Palette) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            formField("Ürün", text: $form.items[index].name)
            HStack {
                formField("Adet", text: $form.items[index].quantity)
                formField("Fiyat", text: $form.items[index].price)
            }
            formField("KDV %", text: $form.items[index].taxRate)
            if form.items.count > 1 {
                Button("Kalemi sil", role: .destructive) {
                    form.items.remove(at: index)
                }
                .font(.caption)
            }
        }
        .cardStyle()
    }

    @ViewBuilder
    private func itemReadOnly(_ item: ReceiptItem, p: AppTheme.Palette) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.name ?? "—").font(.subheadline.weight(.medium))
            Text("\(item.quantity.map { String($0) } ?? "—") × \(Formatters.money(item.price))")
                .font(.caption)
                .foregroundStyle(p.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    @ViewBuilder
    private func detailRow(_ label: String, _ value: String?, _ p: AppTheme.Palette) -> some View {
        HStack {
            Text(label).font(.caption).foregroundStyle(p.textMuted)
            Spacer()
            Text(value?.isEmpty == false ? value! : "—").foregroundStyle(p.text)
        }
    }

    @ViewBuilder
    private func formField(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.caption).foregroundStyle(p.textMuted)
            TextField("", text: text).themedTextField()
        }
    }

    private func load() async {
        loading = true
        defer { loading = false }
        do {
            let r = try await APIClient.shared.receipt(id: receiptId)
            receipt = r
            form = ReceiptFormState.from(r)
        } catch let err {
            errorMessage = (err as? LocalizedError)?.errorDescription ?? "Yüklenemedi"
        }
    }

    private func save() async {
        saving = true
        defer { saving = false }
        do {
            let updated = try await APIClient.shared.updateReceipt(id: receiptId, payload: form.toPayload())
            receipt = updated
            form = ReceiptFormState.from(updated)
            editing = false
        } catch let err {
            errorMessage = (err as? LocalizedError)?.errorDescription ?? "Kaydedilemedi"
        }
    }

    private func deleteReceipt() async {
        do {
            _ = try await APIClient.shared.deleteReceipt(id: receiptId)
            dismiss()
        } catch let err {
            errorMessage = (err as? LocalizedError)?.errorDescription ?? "Silinemedi"
        }
    }
}

struct ReceiptFormState {
    var storeName = ""
    var taxId = ""
    var category = SpendingCategory.other.rawValue
    var date = ""
    var time = ""
    var receiptNo = ""
    var taxPrice = ""
    var totalPrice = ""
    var items: [LineForm] = []

    struct LineForm {
        var name = ""
        var quantity = ""
        var price = ""
        var taxRate = ""
        static let empty = LineForm()
    }

    static let empty = ReceiptFormState()

    static func from(_ r: Receipt) -> ReceiptFormState {
        ReceiptFormState(
            storeName: r.storeName ?? "",
            taxId: r.taxId ?? "",
            category: CategoryStyle.normalize(r.spendingCategory).rawValue,
            date: r.receiptDate.map { String($0.prefix(10)) } ?? "",
            time: r.receiptTime ?? "",
            receiptNo: r.receiptNo ?? "",
            taxPrice: r.taxPrice ?? "",
            totalPrice: r.totalPrice ?? "",
            items: r.items.map {
                LineForm(
                    name: $0.name ?? "",
                    quantity: $0.quantity.map { String($0) } ?? "",
                    price: $0.price ?? "",
                    taxRate: $0.taxRate ?? ""
                )
            }
        )
    }

    func toPayload() -> ReceiptUpdatePayload {
        ReceiptUpdatePayload(
            storeName: storeName.nilIfEmpty,
            taxId: taxId.nilIfEmpty,
            spendingCategory: category.nilIfEmpty,
            date: date.nilIfEmpty,
            time: time.nilIfEmpty,
            receiptNo: receiptNo.nilIfEmpty,
            taxPrice: taxPrice.nilIfEmpty,
            totalPrice: totalPrice.nilIfEmpty,
            items: items.map {
                ReceiptLinePayload(
                    name: $0.name.nilIfEmpty,
                    quantity: $0.quantity.nilIfEmpty,
                    price: $0.price.nilIfEmpty,
                    taxRate: $0.taxRate.nilIfEmpty
                )
            }
        )
    }
}

private extension String {
    var nilIfEmpty: String? {
        let t = trimmingCharacters(in: .whitespaces)
        return t.isEmpty ? nil : t
    }
}
