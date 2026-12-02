# Changelog

## 9.0.0

### Breaking changes

- Require Capacitor 9, Node.js 24 or later, iOS 16 or later, and Android API 26 or later. Android builds use SDK 37.
- Resolve Capacitor from its source-based Swift package. The plugin no longer requires the optional Cordova product.

### Changes

- Update the Android build for AGP 9.4.1 and Gradle 9.8.2, and verify the example with R8 enabled for release builds.
- Move the iOS example to Swift Package Manager and the Capacitor 9 SwiftUI entry point. Compile the plugin in Swift 6 mode and use `UIGraphicsImageRenderer` for resizing, preserving opaque JPEGs and keeping both dimensions at least one pixel.
- Update the example to Vite 8 and add controls for image format, compression quality, and the App Group.
- Upgrade the TypeScript, ESLint, and formatting toolchain. Validate the same npm tarball on both platforms before release.

## 8.1.0

- Add configurable JPEG, PNG, and WebP output, plus adjustable compression quality.
- Validate filename extensions against the output format and preserve image transparency during automatic format selection. See [the 8.1.0 migration notes](./BREAKING.md).
