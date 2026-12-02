import Capacitor
import Foundation

/// Please read the Capacitor iOS Plugin Development Guide
/// here: https://capacitorjs.com/docs/plugins/ios
@objc(WidgetImageStorePlugin)
public class WidgetImageStorePlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "WidgetImageStorePlugin"
    public let jsName = "WidgetImageStore"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "save", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "delete", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "deleteExcept", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "list", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "exists", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "getPath", returnType: CAPPluginReturnPromise)
    ]
    private let implementation = WidgetImageStore()

    @objc public func save(_ call: CAPPluginCall) {
        guard let base64 = call.getString("base64"),
            let filename = call.getString("filename"),
            let appGroup = call.getString("appGroup")
        else {
            call.reject("Missing parameters")
            return
        }

        let fileURL: URL
        switch WidgetImageStorePathGuard.resolveFileURLWithReason(filename: filename, appGroup: appGroup) {
        case .success(let resolvedURL):
            fileURL = resolvedURL
        case .failure(let error):
            switch error {
            case .invalidFilename, .invalidPath:
                call.reject("Invalid filename or path")
            case .appGroupUnavailable:
                call.reject("App group container unavailable. Check appGroup configuration.")
            }
            return
        }

        let encodedData: Data
        do {
            encodedData = try WidgetImageEncoder.encode(
                base64,
                filename: filename,
                resize: call.getBool("resize") ?? false,
                format: call.getString("format"),
                quality: call.getDouble("quality") ?? 0.85
            )
        } catch {
            call.reject(error.localizedDescription)
            return
        }
        do {
            try encodedData.write(to: fileURL, options: .atomic)
            call.resolve(["path": fileURL.path])
        } catch {
            call.reject("File write error: \(error.localizedDescription)")
        }
    }

    @objc func delete(_ call: CAPPluginCall) {
        let filename = call.getString("filename") ?? ""
        let appGroup = call.getString("appGroup") ?? ""

        guard !filename.isEmpty && !appGroup.isEmpty else {
            call.reject("Filename and App Group are required")
            return
        }
        guard WidgetImageStorePathGuard.isSafeFilename(filename) else {
            call.reject("Invalid filename or path")
            return
        }

        if implementation.deleteImage(filename, appGroup: appGroup) {
            call.resolve()
        } else {
            call.reject("Failed to delete image")
        }
    }

    @objc public func deleteExcept(_ call: CAPPluginCall) {
        guard let appGroup = call.getString("appGroup"),
            let keep = call.getArray("keep", String.self)
        else {
            call.reject("Missing parameters")
            return
        }

        implementation.deleteExcept(keep: keep, appGroup: appGroup)
        call.resolve()
    }

    @objc public func list(_ call: CAPPluginCall) {
        guard let appGroup = call.getString("appGroup") else {
            call.reject("Missing appGroup")
            return
        }

        let files = implementation.listImages(appGroup: appGroup)
        call.resolve(["files": files])
    }

    @objc public func exists(_ call: CAPPluginCall) {
        guard let filename = call.getString("filename"),
            let appGroup = call.getString("appGroup")
        else {
            call.reject("Missing parameters")
            return
        }
        guard WidgetImageStorePathGuard.isSafeFilename(filename) else {
            call.reject("Invalid filename or path")
            return
        }
        let exists = implementation.imageExists(filename: filename, appGroup: appGroup)
        call.resolve(["exists": exists])
    }

    @objc public func getPath(_ call: CAPPluginCall) {
        guard let filename = call.getString("filename"),
            let appGroup = call.getString("appGroup")
        else {
            call.reject("Missing parameters")
            return
        }
        guard WidgetImageStorePathGuard.isSafeFilename(filename) else {
            call.reject("Invalid filename or path")
            return
        }
        guard let path = implementation.imagePath(filename: filename, appGroup: appGroup) else {
            call.reject("Path unavailable")
            return
        }
        call.resolve(["path": path])
    }
}
