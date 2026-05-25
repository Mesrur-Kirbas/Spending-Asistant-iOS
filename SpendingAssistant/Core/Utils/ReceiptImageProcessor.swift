import UIKit

/// Eski mobil uygulama ile aynı mantık: EXIF yönünü piksele uygula, ardından JPEG yükle.
/// Orijinal dosya baytları gönderilmez; aksi halde EXIF rotasyonu backend'de bozulabilir.
enum ReceiptImageProcessor {
    static func prepareForUpload(image: UIImage) -> (data: Data, filename: String, mimeType: String) {
        let normalized = image.normalizedForUpload()
        if let jpeg = normalized.jpegFullResolution(quality: 0.95), !jpeg.isEmpty {
            return (jpeg, "receipt.jpg", "image/jpeg")
        }
        if let jpeg = normalized.jpegData(compressionQuality: 0.95), !jpeg.isEmpty {
            return (jpeg, "receipt.jpg", "image/jpeg")
        }
        let fallback = normalized.jpegFullResolution(quality: 1.0) ?? Data()
        return (fallback, "receipt.jpg", "image/jpeg")
    }
}

extension UIImage {
    /// Kamera/galeri EXIF yönünü piksele uygular; aksi halde backend modeli fişi yan okuyabilir.
    func normalizedForUpload() -> UIImage {
        guard imageOrientation != .up else { return self }
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: size))
        }
    }

    var pixelSize: CGSize {
        if let cgImage {
            return CGSize(width: cgImage.width, height: cgImage.height)
        }
        return CGSize(width: size.width * scale, height: size.height * scale)
    }

    /// Tam piksel çözünürlükte JPEG — `UIImage.size` (point) ile sıkıştırma hatasını önler.
    func jpegFullResolution(quality: CGFloat) -> Data? {
        let target = pixelSize
        guard target.width > 0, target.height > 0 else { return nil }

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true

        let rendered = UIGraphicsImageRenderer(size: target, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: target))
        }
        return rendered.jpegData(compressionQuality: quality)
    }
}
