import Foundation
import QuickLook
import UIKit
import UniformTypeIdentifiers

public struct FileOpenerRequest {
    public let filePath: String
    public let contentType: String?
    public let openWithDefault: Bool
    public let chooserPosition: CGPoint?

    public init(
        filePath: String,
        contentType: String? = nil,
        openWithDefault: Bool = true,
        chooserPosition: CGPoint? = nil
    ) {
        self.filePath = filePath
        self.contentType = contentType
        self.openWithDefault = openWithDefault
        self.chooserPosition = chooserPosition
    }
}

public enum FileOpenerError: LocalizedError {
    case invalidFilePath
    case fileNotFound(String)
    case viewControllerUnavailable
    case noAppFound

    public var code: String {
        switch self {
        case .invalidFilePath:
            return "INVALID_FILE_PATH"
        case .fileNotFound:
            return "FILE_NOT_FOUND"
        case .viewControllerUnavailable:
            return "VIEW_CONTROLLER_UNAVAILABLE"
        case .noAppFound:
            return "NO_APP_FOUND"
        }
    }

    public var errorDescription: String? {
        switch self {
        case .invalidFilePath:
            return "filePath must be a non-empty local file path or file:// URL."
        case .fileNotFound(let path):
            return "File does not exist at path: \(path)"
        case .viewControllerUnavailable:
            return "Unable to present file viewer: active view controller is unavailable."
        case .noAppFound:
            return "No application found to open this file."
        }
    }
}

@objc public class FileOpener: NSObject, UIDocumentInteractionControllerDelegate {
    private var documentController: UIDocumentInteractionController?
    private weak var presentingViewController: UIViewController?

    public func resolveFileURL(_ filePath: String) -> URL? {
        let trimmed = filePath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return nil
        }

        if trimmed.hasPrefix("file://") {
            if let parsedURL = URL(string: trimmed), parsedURL.isFileURL {
                return parsedURL
            }
            let rawPath = String(trimmed.dropFirst("file://".count))
            let decodedPath = rawPath.removingPercentEncoding ?? rawPath
            guard !decodedPath.isEmpty else {
                return nil
            }
            return URL(fileURLWithPath: decodedPath)
        }

        if trimmed.contains("://") {
            return nil
        }

        return URL(fileURLWithPath: trimmed)
    }

    public func resolveUTI(contentType: String?, fileURL: URL) -> String? {
        if let contentType = contentType?.trimmingCharacters(in: .whitespacesAndNewlines), !contentType.isEmpty {
            if let utType = UTType(mimeType: contentType) {
                return utType.identifier
            }
            if let utType = UTType(contentType) {
                return utType.identifier
            }
        }

        let ext = fileURL.pathExtension
        if !ext.isEmpty, let utType = UTType(filenameExtension: ext) {
            return utType.identifier
        }

        return nil
    }

    public func canPreview(_ fileURL: URL) -> Bool {
        return QLPreviewController.canPreview(fileURL as QLPreviewItem)
    }

    public func open(
        request: FileOpenerRequest,
        from rootViewController: UIViewController?,
        completion: @escaping (FileOpenerError?) -> Void
    ) {
        guard let fileURL = resolveFileURL(request.filePath) else {
            completion(.invalidFilePath)
            return
        }

        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            completion(.fileNotFound(fileURL.path))
            return
        }

        DispatchQueue.main.async { [weak self] in
            guard let self = self, let rootVC = rootViewController else {
                completion(.viewControllerUnavailable)
                return
            }

            self.presentDocument(fileURL: fileURL, request: request, from: rootVC, completion: completion)
        }
    }

    private func presentDocument(
        fileURL: URL,
        request: FileOpenerRequest,
        from rootViewController: UIViewController,
        completion: (FileOpenerError?) -> Void
    ) {
        let topVC = topMostViewController(from: rootViewController)
        let controller = UIDocumentInteractionController(url: fileURL)
        controller.delegate = self

        if let uti = resolveUTI(contentType: request.contentType, fileURL: fileURL) {
            controller.uti = uti
        }

        presentingViewController = topVC
        documentController = controller

        let anchorRect = makeAnchorRect(chooserPosition: request.chooserPosition, in: topVC.view)
        let presented = presentController(
            controller,
            openWithDefault: request.openWithDefault,
            anchorRect: anchorRect,
            in: topVC.view
        )

        if presented {
            completion(nil)
        } else {
            clearController(ifMatching: controller)
            completion(.noAppFound)
        }
    }

    private func makeAnchorRect(chooserPosition: CGPoint?, in view: UIView) -> CGRect {
        if let point = chooserPosition {
            return CGRect(x: point.x, y: point.y, width: 1, height: 1)
        }
        return CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
    }

    private func presentController(
        _ controller: UIDocumentInteractionController,
        openWithDefault: Bool,
        anchorRect: CGRect,
        in view: UIView
    ) -> Bool {
        if openWithDefault && controller.presentPreview(animated: true) {
            return true
        }
        if controller.presentOpenInMenu(from: anchorRect, in: view, animated: true) {
            return true
        }
        return controller.presentOptionsMenu(from: anchorRect, in: view, animated: true)
    }

    private func topMostViewController(from rootViewController: UIViewController) -> UIViewController {
        var current = rootViewController
        while let presented = current.presentedViewController, !presented.isBeingDismissed {
            current = presented
        }
        return current
    }

    private func clearController(ifMatching controller: UIDocumentInteractionController) {
        if documentController === controller {
            documentController = nil
            presentingViewController = nil
        }
    }

    // MARK: - UIDocumentInteractionControllerDelegate

    public func documentInteractionControllerViewControllerForPreview(
        _ controller: UIDocumentInteractionController
    ) -> UIViewController {
        return presentingViewController ?? UIViewController()
    }

    public func documentInteractionControllerDidEndPreview(_ controller: UIDocumentInteractionController) {
        clearController(ifMatching: controller)
    }

    public func documentInteractionControllerDidDismissOpenInMenu(_ controller: UIDocumentInteractionController) {
        clearController(ifMatching: controller)
    }

    public func documentInteractionControllerDidDismissOptionsMenu(_ controller: UIDocumentInteractionController) {
        clearController(ifMatching: controller)
    }
}
