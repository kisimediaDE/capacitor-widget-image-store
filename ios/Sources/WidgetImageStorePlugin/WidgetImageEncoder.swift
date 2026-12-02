import Foundation
import ImageIO
import UIKit
import UniformTypeIdentifiers

enum WidgetImageEncoder {
    enum Format: String {
        case jpeg
        case png
        case webp

        init?(identifier: String) {
            let normalized = identifier.lowercased()
            self.init(rawValue: normalized == "jpg" ? "jpeg" : normalized)
        }

        var extensions: [String] {
            self == .jpeg ? ["jpg", "jpeg"] : [rawValue]
        }
    }

    enum EncodingError: LocalizedError {
        case invalidFormat
        case decodingFailed
        case extensionMismatch(Format, String)
        case conversionFailed

        var errorDescription: String? {
            switch self {
            case .invalidFormat:
                return "Invalid format. Supported values: auto, jpeg, jpg, png, webp"
            case .decodingFailed:
                return "Image decoding failed"
            case .extensionMismatch(let format, let actualExtension):
                let expectedExtensions = format.extensions.joined(separator: "/")
                return "Filename extension '\(actualExtension)' does not match resolved format '\(format.rawValue)'. Use .\(expectedExtensions)."
            case .conversionFailed:
                return "Image conversion failed"
            }
        }
    }

    static func encode(_ base64: String, filename: String, resize: Bool, format: String?, quality: Double) throws -> Data {
        let requestedFormat = format.flatMap(Format.init(identifier:))
        if let format, format.lowercased() != "auto", requestedFormat == nil {
            throw EncodingError.invalidFormat
        }

        let prefix = base64.prefixMatch(of: /^data:image\/([^;]+);base64,/.ignoresCase())
        let payload = prefix.map { base64[$0.range.upperBound...] } ?? base64[...]
        guard let data = Data(base64Encoded: String(payload)), let originalImage = UIImage(data: data) else {
            throw EncodingError.decodingFailed
        }

        let fileExtension = (filename as NSString).pathExtension.lowercased()
        let sourceFormat = prefix.flatMap { Format(identifier: String($0.1)) }
        let hasAlpha = imageHasAlpha(originalImage)
        let outputFormat = requestedFormat ?? automaticFormat(
            preferred: sourceFormat ?? Format(identifier: fileExtension), hasAlpha: hasAlpha)
        guard fileExtension.isEmpty || outputFormat.extensions.contains(fileExtension) else {
            throw EncodingError.extensionMismatch(outputFormat, fileExtension)
        }

        let image = resize ? resizedImage(originalImage, hasAlpha: hasAlpha) : originalImage
        let boundedQuality = quality.isFinite ? max(0.0, min(quality, 1.0)) : 0.85
        guard let encoded = encodedData(from: image, format: outputFormat, quality: boundedQuality) else {
            throw EncodingError.conversionFailed
        }
        return encoded
    }

    private static func automaticFormat(preferred: Format?, hasAlpha: Bool) -> Format {
        if preferred == .jpeg, hasAlpha {
            return .png
        }
        return preferred ?? (hasAlpha ? .png : .jpeg)
    }

    private static func imageHasAlpha(_ image: UIImage) -> Bool {
        switch resolvedCGImage(from: image)?.alphaInfo {
        case .first, .last, .premultipliedFirst, .premultipliedLast, .alphaOnly:
            return true
        default:
            return false
        }
    }

    private static func resizedImage(_ image: UIImage, hasAlpha: Bool) -> UIImage {
        let maxDimension: CGFloat = 1024
        let largestDimension = max(image.size.width, image.size.height)
        guard largestDimension > maxDimension else { return image }

        let scale = maxDimension / largestDimension
        let resizedSize = CGSize(
            width: max(1, (image.size.width * scale).rounded()),
            height: max(1, (image.size.height * scale).rounded())
        )
        return renderImage(image, size: resizedSize, opaque: !hasAlpha, scale: 1)
    }

    private static func renderImage(_ image: UIImage, size: CGSize, opaque: Bool, scale: CGFloat) -> UIImage {
        let rendererFormat = UIGraphicsImageRendererFormat()
        rendererFormat.opaque = opaque
        rendererFormat.scale = scale

        let renderer = UIGraphicsImageRenderer(size: size, format: rendererFormat)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }

    private static func resolvedCGImage(from image: UIImage) -> CGImage? {
        if let cgImage = image.cgImage {
            return cgImage
        }
        guard image.size.width > 0, image.size.height > 0 else {
            return nil
        }
        return renderImage(image, size: image.size, opaque: false, scale: image.scale).cgImage
    }

    private static func encodedData(from image: UIImage, format: Format, quality: Double) -> Data? {
        switch format {
        case .jpeg:
            return image.jpegData(compressionQuality: quality)
        case .png:
            return image.pngData()
        case .webp:
            return webpData(from: image, quality: quality)
        }
    }

    private static func webpData(from image: UIImage, quality: Double) -> Data? {
        guard let cgImage = resolvedCGImage(from: image) else {
            return nil
        }

        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, UTType.webP.identifier as CFString, 1, nil) else {
            return nil
        }

        let options: [CFString: Any] = [kCGImageDestinationLossyCompressionQuality: quality]
        CGImageDestinationAddImage(destination, cgImage, options as CFDictionary)
        guard CGImageDestinationFinalize(destination) else {
            return nil
        }
        return data as Data
    }
}
