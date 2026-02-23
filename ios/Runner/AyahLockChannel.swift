import UIKit
import Flutter
import WidgetKit

/// Platform channel handler for AyahLock iOS-specific features.
///
/// Handles:
/// - App Group data operations
/// - Widget timeline reload triggers
/// - App lifecycle events for widget sync
class AyahLockChannel {
    
    static let channelName = "com.ayahlock/app_group"
    
    private var channel: FlutterMethodChannel?
    
    func register(with controller: FlutterViewController) {
        channel = FlutterMethodChannel(
            name: AyahLockChannel.channelName,
            binaryMessenger: controller.binaryMessenger
        )
        
        channel?.setMethodCallHandler { [weak self] (call, result) in
            self?.handleMethodCall(call, result: result)
        }
    }
    
    private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
            
        case "reloadWidgetTimeline":
            // Force reload all AyahLock widget timelines
            if #available(iOS 14.0, *) {
                WidgetCenter.shared.reloadAllTimelines()
            }
            result(true)
            
        case "reloadSpecificWidget":
            // Reload a specific widget kind
            if #available(iOS 14.0, *) {
                WidgetCenter.shared.reloadTimelines(ofKind: "AyahLockWidget")
            }
            result(true)
            
        case "getWidgetInfo":
            // Get info about installed widgets
            if #available(iOS 14.0, *) {
                WidgetCenter.shared.getCurrentConfigurations { widgetInfos in
                    switch widgetInfos {
                    case .success(let infos):
                        let widgetData = infos.map { info -> [String: Any] in
                            return [
                                "kind": info.kind,
                                "family": "\(info.family)",
                            ]
                        }
                        result(widgetData)
                    case .failure(let error):
                        result(FlutterError(
                            code: "WIDGET_ERROR",
                            message: error.localizedDescription,
                            details: nil
                        ))
                    }
                }
            } else {
                result(FlutterError(
                    code: "UNSUPPORTED",
                    message: "WidgetKit requires iOS 14+",
                    details: nil
                ))
            }
            
        case "writeToAppGroup":
            // Write a key-value pair to App Group UserDefaults
            guard let args = call.arguments as? [String: Any],
                  let key = args["key"] as? String,
                  let value = args["value"] else {
                result(FlutterError(
                    code: "INVALID_ARGS",
                    message: "Missing key or value",
                    details: nil
                ))
                return
            }
            
            let defaults = UserDefaults(suiteName: "group.com.ayahlock.shared")
            defaults?.set(value, forKey: key)
            defaults?.synchronize()
            result(true)
            
        case "readFromAppGroup":
            // Read a value from App Group UserDefaults
            guard let args = call.arguments as? [String: Any],
                  let key = args["key"] as? String else {
                result(FlutterError(
                    code: "INVALID_ARGS",
                    message: "Missing key",
                    details: nil
                ))
                return
            }
            
            let defaults = UserDefaults(suiteName: "group.com.ayahlock.shared")
            let value = defaults?.object(forKey: key)
            result(value)
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
