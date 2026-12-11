import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // The reminders' notifications (flutter_local_notifications): shown
    // while the app is in front, and their taps routed back to it.
    UNUserNotificationCenter.current().delegate = self
    // The background task that tops the reminders up (#1490): its launch
    // handler has to be there before the launch finishes.
    ReminderTopUp.register()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // The state the top-up reads, kept by the runner (ios/Runner/ReminderTopUp.swift).
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "NimanReminderTopUp") {
      ReminderTopUp.attach(messenger: registrar.messenger())
    }
  }
}
