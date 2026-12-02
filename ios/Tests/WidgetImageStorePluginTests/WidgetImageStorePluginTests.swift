import Testing
import UIKit
@testable import WidgetImageStorePlugin

@Test(arguments: ["widget.png", "background image.webp", "Übersicht.jpeg"])
func acceptsImageFilenames(filename: String) {
    #expect(WidgetImageStorePathGuard.isSafeFilename(filename))
}

@Test(arguments: ["", ".", "..", "../widget.png", "folder/widget.png", "folder\\widget.png", "widget\0.png"])
func rejectsInvalidFilenames(filename: String) {
    #expect(!WidgetImageStorePathGuard.isSafeFilename(filename))
}

@Test
func resizingNarrowJPEGProducesNonzeroDimensions() throws {
    let format = UIGraphicsImageRendererFormat()
    format.opaque = true
    format.scale = 1
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 4096, height: 1), format: format)
    let source = renderer.jpegData(withCompressionQuality: 1) { context in
        context.fill(CGRect(x: 0, y: 0, width: 4096, height: 1))
    }

    let result = try WidgetImageEncoder.encode(
        source.base64EncodedString(), filename: "widget.jpg", resize: true, format: "auto", quality: 0.85)
    let image = try #require(UIImage(data: result)?.cgImage)
    #expect(result.starts(with: [0xff, 0xd8]))
    #expect(image.width == 1024)
    #expect(image.height == 1)
}
