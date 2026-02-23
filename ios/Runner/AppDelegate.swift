import UIKit
import Flutter
import WidgetKit

@main
@objc class AppDelegate: FlutterAppDelegate {
    
    private let ayahLockChannel = AyahLockChannel()
    
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        
        // Register platform channel
        if let controller = window?.rootViewController as? FlutterViewController {
            ayahLockChannel.register(with: controller)
        }
        
        GeneratedPluginRegistrant.register(with: self)
        
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    override func applicationDidBecomeActive(_ application: UIApplication) {
        super.applicationDidBecomeActive(application)
        
        // When app becomes active, reload widget timelines
        // This ensures the widget shows the latest ayah
        if #available(iOS 14.0, *) {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    
    override func applicationWillResignActive(_ application: UIApplication) {
        super.applicationWillResignActive(application)
        
        // When app goes to background (likely phone is being locked),
        // reload widget timelines so a new ayah appears
        if #available(iOS 14.0, *) {
            WidgetCenter.shared.reloadTimelines(ofKind: "AyahLockWidget")
        }
    }
}
