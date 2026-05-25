import SwiftUI

struct ReceiptsListView: View {
    @Environment(\.themePalette) private var p
    @State private var receipts: [Receipt] = []
    @State private var filters = ReceiptFilters.empty
    @State private var showFilters = false
    @State private var loading = true
    @State private var errorMessage = ""

    private var filtered: [Receipt] {
        ReceiptFilterLogic.filter(receipts, with: filters)
    }

    var body: some View {
        NavigationStack {
            Group {
                if loading {
                    ProgressView("Fişler yükleniyor…")
                } else if !errorMessage.isEmpty {
                    Text(errorMessage).foregroundStyle(p.destructive).padding()
                } else if receipts.isEmpty {
                    emptyState(p)
                } else {
                    listContent(p)
                }
            }
            .themedBackground()
            .navigationTitle("Fişlerim")
            .withAccountToolbar()
            .toolbar {
                if !receipts.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showFilters = true
                        } label: {
                            Image(systemName: filters.activeCount > 0 ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                        }
                    }
                }
            }
            .sheet(isPresented: $showFilters) {
                ReceiptFiltersSheet(filters: $filters, onClear: { filters = .empty })
            }
            .task { await load() }
            .refreshable { await load() }
        }
    }

    @ViewBuilder
    private func emptyState(_ p: AppTheme.Palette) -> some View {
        VStack(spacing: 12) {
            Text("Henüz fiş yok.")
                .foregroundStyle(p.textMuted)
            NavigationLink { UploadView() } label: {
                Text("İlk fişinizi yükleyin →")
                    .foregroundStyle(p.primary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private func listContent(_ p: AppTheme.Palette) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(receipts.count) fiş kayıtlı · \(filtered.count) gösteriliyor")
                .font(.caption)
                .foregroundStyle(p.textMuted)
                .padding(.horizontal)

            if filtered.isEmpty {
                VStack(spacing: 12) {
                    Text("Filtrelere uygun fiş bulunamadı.")
                        .foregroundStyle(p.textMuted)
                    Button("Filtreleri temizle") { filters = .empty }
                        .foregroundStyle(p.primary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(filtered) { receipt in
                    NavigationLink {
                        ReceiptDetailView(receiptId: receipt.id)
                    } label: {
                        ReceiptRow(receipt: receipt)
                    }
                    .listRowBackground(p.surface)
                }
                .scrollContentBackground(.hidden)
            }
        }
    }

    private func load() async {
        loading = true
        errorMessage = ""
        defer { loading = false }
        do {
            receipts = try await APIClient.shared.receipts()
        } catch let err {
            errorMessage = (err as? LocalizedError)?.errorDescription ?? "Yüklenemedi"
        }
    }
}

struct ReceiptRow: View {
    @Environment(\.themePalette) private var p
    let receipt: Receipt

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(receipt.storeName ?? "Bilinmeyen mağaza")
                        .font(.headline)
                        .foregroundStyle(p.text)
                    CategoryBadge(category: receipt.spendingCategory)
                }
                Text(Formatters.dateString(receipt.receiptDate))
                    .font(.subheadline)
                    .foregroundStyle(p.textMuted)
                if let tax = receipt.taxId, !tax.isEmpty {
                    Text("Vergi no: \(tax)").font(.caption2).foregroundStyle(p.textMuted)
                }
            }
            Spacer()
            Text(Formatters.money(receipt.totalPrice))
                .font(.headline)
                .foregroundStyle(p.primary)
        }
        .padding(.vertical, 4)
    }
}

struct ReceiptFiltersSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.themePalette) private var p
    @Binding var filters: ReceiptFilters
    let onClear: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Arama") {
                    TextField("Mağaza adı", text: $filters.search)
                }
                Section("Kategori") {
                    Picker("Kategori", selection: $filters.category) {
                        Text("Tümü").tag("")
                        ForEach(SpendingCategory.allCases) { cat in
                            Text(cat.rawValue).tag(cat.rawValue)
                        }
                    }
                }
                Section("Tarih") {
                    TextField("Başlangıç (YYYY-MM-DD)", text: $filters.dateFrom)
                    TextField("Bitiş (YYYY-MM-DD)", text: $filters.dateTo)
                }
                Section("Diğer") {
                    TextField("Vergi no", text: $filters.taxId)
                    TextField("Belge no", text: $filters.receiptNo)
                }
            }
            .navigationTitle("Filtreler")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Kapat") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Temizle", action: onClear)
                        .foregroundStyle(p.primary)
                }
            }
        }
    }
}
