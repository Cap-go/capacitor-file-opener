import Capacitor
import Foundation
import UIKit

@objc(FileOpenerPlugin)
public class FileOpenerPlugin: CAPPlugin, CAPBridgedPlugin {
    private let pluginVersion: String = "9.0.0"

    public let identifier = "FileOpenerPlugin"
    public let jsName = "FileOpener"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "open", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "getPluginVersion", returnType: CAPPluginReturnPromise)
    ]

    private let implementation = FileOpener()

    @objc func open(_ call: CAPPluginCall) {
        guard let filePath = call.getString("filePath"),
              !filePath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            call.reject("filePath must be provided.", FileOpenerError.invalidFilePath.code)
            return
        }

        let contentType = call.getString("contentType")
        let openWithDefault = call.getBool("openWithDefault") ?? true

        var chooserPosition: CGPoint?
        if let position = call.getObject("chooserPosition"),
           let xValue = (position["x"] as? NSNumber)?.doubleValue,
           let yValue = (position["y"] as? NSNumber)?.doubleValue {
            chooserPosition = CGPoint(x: xValue, y: yValue)
        }

        let request = FileOpenerRequest(
            filePath: filePath,
            contentType: contentType,
            openWithDefault: openWithDefault,
            chooserPosition: chooserPosition
        )

        implementation.open(request: request, from: bridge?.viewController) { error in
            if let error = error {
                call.reject(error.localizedDescription, error.code, error)
                return
            }
            call.resolve()
        }
    }

    @objc func getPluginVersion(_ call: CAPPluginCall) {
        call.resolve([
            "version": self.pluginVersion
        ])
    }
}
