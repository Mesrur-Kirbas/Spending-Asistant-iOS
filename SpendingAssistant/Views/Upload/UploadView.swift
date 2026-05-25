import PhotosUI
import SwiftUI

struct UploadView: View {
    @Environment(\.themePalette) private var p
    @State private var pickerItem: PhotosPickerItem?
    @State private var previewImage: UIImage?
    @State private var imageData: Data?
    @State private var uploadFilename = "receipt.jpg"
    @State private var uploadMime = "image/jpeg"
    @State private var loading = false
    @State private var saving = false
    @State private var errorMessage = ""
    @State private var successMessage = ""
    @State private var analysis: ReceiptAnalyzeResult?
    @State private var showReview = false
    @State private var showCamera = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("Görsel yönü düzeltilerek yüklenir (eski uygulama ile aynı). Kamera veya galeriden seçin; analiz birkaç dakika sürebilir.")
                    .font(.subheadline)
                    .foregroundStyle(p.textMuted)

                previewArea(p)

                HStack(spacing: 12) {
                    Button {
                        showCamera = true
                    } label: {
                        Label("Kamera", systemImage: "camera.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SecondaryButtonStyle())

                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Label("Galeri", systemImage: "photo.on.rectangle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }

                if let imageData {
                    Text("Hazır: \(uploadFilename) · \(ByteCountFormatter.string(fromByteCount: Int64(imageData.count), countStyle: .file))")
                        .font(.caption2)
                        .foregroundStyle(p.textMuted)
                }

                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .font(.subheadline)
                        .foregroundStyle(p.destructive)
                        .padding(10)
                        .background(p.destructive.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                if !successMessage.isEmpty {
                    Text(successMessage)
                        .font(.subheadline)
                        .foregroundStyle(Color(hex: 0x15803D))
                        .padding(10)
                        .background(Color(hex: 0x15803D).opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Button(loading ? "Analiz ediliyor…" : "Yükle ve analiz et") {
                    Task { await analyze() }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(loading || saving || imageData == nil)

                Spacer()
            }
            .padding()
            .themedBackground()
            .navigationTitle("Fiş yükle")
            .withAccountToolbar()
            .onChange(of: pickerItem) { _, newItem in
                Task { await loadImage(from: newItem) }
            }
            .fullScreenCover(isPresented: $showCamera) {
                CameraPicker { image, data in
                    applyImage(image, originalData: data, filename: "receipt.jpg")
                }
                .ignoresSafeArea()
            }
            .sheet(isPresented: $showReview) {
                if let analysis, let previewImage {
                    ReceiptReviewSheet(
                        analysis: analysis,
                        preview: previewImage,
                        saving: saving,
                        onConfirm: { payload in
                            Task { await confirm(payload) }
                        },
                        onClose: {
                            if !saving { showReview = false }
                        }
                    )
                }
            }
        }
    }

    @ViewBuilder
    private func previewArea(_ p: AppTheme.Palette) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                .strokeBorder(p.primary.opacity(0.25), style: StrokeStyle(lineWidth: 2, dash: [8]))
                .background(p.primarySoft.opacity(0.2))
            if let previewImage {
                Image(uiImage: previewImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 260)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding()
            } else {
                Text("Önizleme")
                    .foregroundStyle(p.textMuted)
            }
        }
        .frame(minHeight: 200)
    }

    private func loadImage(from item: PhotosPickerItem?) async {
        guard let item else { return }
        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else {
            errorMessage = "Görsel okunamadı"
            return
        }
        let ext = item.supportedContentTypes.first?.preferredFilenameExtension ?? "jpg"
        applyImage(image, originalData: data, filename: "receipt.\(ext)")
    }

    private func applyImage(_ image: UIImage, originalData: Data?, filename: String?) {
        errorMessage = ""
        successMessage = ""
        analysis = nil
        showReview = false
        let prepared = ReceiptImageProcessor.prepareForUpload(image: image)
        previewImage = UIImage(data: prepared.data) ?? image
        imageData = prepared.data
        uploadFilename = prepared.filename
        uploadMime = prepared.mimeType
    }

    private func clearUploadForm() {
        pickerItem = nil
        previewImage = nil
        imageData = nil
        analysis = nil
        showReview = false
        uploadFilename = "receipt.jpg"
        uploadMime = "image/jpeg"
    }

    private func analyze() async {
        guard let imageData, !imageData.isEmpty else {
            errorMessage = "Lütfen bir görsel seçin"
            return
        }
        loading = true
        errorMessage = ""
        successMessage = ""
        defer { loading = false }
        do {
            let result = try await APIClient.shared.analyzeReceipt(
                imageData: imageData,
                filename: uploadFilename,
                mimeType: uploadMime
            )
            analysis = result
            if result.fields.isEmpty && result.items.isEmpty {
                errorMessage = "Model sonuç döndürmedi. Daha net bir fotoğraf deneyin veya web üzerinden test edin."
            } else {
                showReview = true
            }
        } catch let err {
            errorMessage = (err as? LocalizedError)?.errorDescription ?? "Analiz başarısız"
        }
    }

    private func confirm(_ payload: ReceiptConfirmPayload) async {
        saving = true
        errorMessage = ""
        defer { saving = false }
        do {
            _ = try await APIClient.shared.confirmReceipt(payload)
            showReview = false
            clearUploadForm()
            successMessage = "Fiş kaydedildi."
        } catch let err {
            errorMessage = (err as? LocalizedError)?.errorDescription ?? "Kayıt başarısız"
        }
    }
}
