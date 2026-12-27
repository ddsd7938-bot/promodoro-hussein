import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, UNUserNotificationCenterDelegate {
  private let channelName = "com.husseinali.pomodoro/native"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handleMethodCall(call: call, result: result)
    }
  }

  private func handleMethodCall(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformInfo":
      result([
        "platform": "ios",
        "supportsAlternateIcon": UIApplication.shared.supportsAlternateIcons,
        "supportsPinShortcut": false,
      ])

    case "setAppIcon":
      guard let args = call.arguments as? [String: Any],
            let iconId = args["iconId"] as? String else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing iconId", details: nil))
        return
      }
      DispatchQueue.main.async {
        guard UIApplication.shared.supportsAlternateIcons else {
          result(false)
          return
        }
        let targetName: String? = (iconId == "classic_crimson") ? nil : iconId
        UIApplication.shared.setAlternateIconName(targetName) { error in
          if let error = error {
            result(FlutterError(code: "ICON_ERROR", message: error.localizedDescription, details: nil))
          } else {
            result(true)
          }
        }
      }

    case "requestNotificationPermission":
      UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
        DispatchQueue.main.async {
          result(granted)
        }
      }

    case "scheduleNotification":
      guard let args = call.arguments as? [String: Any],
            let title = args["title"] as? String,
            let body = args["body"] as? String,
            let delaySeconds = args["delaySeconds"] as? Int else {
        result(false)
        return
      }
      let center = UNUserNotificationCenter.current()
      center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
        guard granted else {
          DispatchQueue.main.async { result(false) }
          return
        }
        center.removePendingNotificationRequests(withIdentifiers: ["pomodoro_timer_complete"])
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(
          timeInterval: TimeInterval(max(1, delaySeconds)),
          repeats: false
        )
        let req = UNNotificationRequest(
          identifier: "pomodoro_timer_complete",
          content: content,
          trigger: trigger
        )
        center.add(req) { error in
          DispatchQueue.main.async {
            result(error == nil)
          }
        }
      }

    case "showNotification":
      guard let args = call.arguments as? [String: Any],
            let title = args["title"] as? String,
            let body = args["body"] as? String else {
        result(false)
        return
      }
      let content = UNMutableNotificationContent()
      content.title = title
      content.body = body
      content.sound = .default
      let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.5, repeats: false)
      let req = UNNotificationRequest(
        identifier: "pomodoro_instant_\(Date().timeIntervalSince1970)",
        content: content,
        trigger: trigger
      )
      UNUserNotificationCenter.current().add(req) { error in
        DispatchQueue.main.async { result(error == nil) }
      }

    case "cancelScheduledNotification":
      UNUserNotificationCenter.current().removePendingNotificationRequests(
        withIdentifiers: ["pomodoro_timer_complete"]
      )
      result(true)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    if #available(iOS 14.0, *) {
      completionHandler([.banner, .sound, .list])
    } else {
      completionHandler([.alert, .sound])
    }
  }
}
