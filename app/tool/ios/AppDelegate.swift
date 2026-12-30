import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
    private let notifications = RepLogNotifications()
    private let transparency = TransparencyStream()

    override func application(_ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let launched = super.application(application, didFinishLaunchingWithOptions: launchOptions)
        UNUserNotificationCenter.current().delegate = notifications
        return launched
    }

    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
        let messenger = engineBridge.applicationRegistrar.messenger()
        FlutterMethodChannel(name: "replog/notifications", binaryMessenger: messenger)
            .setMethodCallHandler { [weak self] call, result in
                guard let self = self else { result(FlutterMethodNotImplemented); return }
                self.notifications.handle(call, result)
            }
        FlutterMethodChannel(name: "replog/appearance", binaryMessenger: messenger)
            .setMethodCallHandler { call, result in
                guard call.method == "launcherIcon",
                      let args = call.arguments as? [String: Any],
                      let theme = args["theme"] as? String,
                      ["sage", "concrete", "olive", "terracotta", "lavender", "indigo", "iceblue", "graphite"].contains(theme)
                else { result(FlutterMethodNotImplemented); return }
                let application = UIApplication.shared
                let name: String? = theme == "sage" ? nil : "RepLog_\(theme)"
                guard application.supportsAlternateIcons else {
                    result(FlutterError(code: "icons", message: "Das Gerät unterstützt keinen Symbolwechsel.", details: nil)); return
                }
                if application.alternateIconName == name { result(nil); return }
                application.setAlternateIconName(name) { error in
                    DispatchQueue.main.async {
                        if let error = error { result(FlutterError(code: "icons", message: error.localizedDescription, details: nil)) }
                        else { result(nil) }
                    }
                }
            }
        FlutterEventChannel(name: "replog/reduceTransparency", binaryMessenger: messenger)
            .setStreamHandler(transparency)
        FlutterMethodChannel(name: "replog/privacy", binaryMessenger: messenger)
            .setMethodCallHandler { call, result in
                guard call.method == "protectLocalDirectory",
                      let args = call.arguments as? [String: Any],
                      let path = args["path"] as? String
                else { result(FlutterMethodNotImplemented); return }
                do {
                    var url = URL(fileURLWithPath: path, isDirectory: true)
                    var values = URLResourceValues()
                    values.isExcludedFromBackup = true
                    try url.setResourceValues(values)
                    try FileManager.default.setAttributes([.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication], ofItemAtPath: path)
                    result(nil)
                } catch {
                    result(FlutterError(code: "local_protection", message: "Lokaler Datenschutz konnte nicht gesetzt werden.", details: nil))
                }
            }
    }
}

final class TransparencyStream: NSObject, FlutterStreamHandler {
    private var observer: NSObjectProtocol?
    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        stop()
        events(UIAccessibility.isReduceTransparencyEnabled)
        observer = NotificationCenter.default.addObserver(forName: UIAccessibility.reduceTransparencyStatusDidChangeNotification, object: nil, queue: .main) { _ in
            events(UIAccessibility.isReduceTransparencyEnabled)
        }
        return nil
    }
    func onCancel(withArguments arguments: Any?) -> FlutterError? { stop(); return nil }
    private func stop() { if let observer = observer { NotificationCenter.default.removeObserver(observer) }; observer = nil }
    deinit { stop() }
}

final class RepLogNotifications: NSObject, UNUserNotificationCenterDelegate {
    private let center = UNUserNotificationCenter.current()
    private let prefix = "replog."
    private var lastConfiguration: Task<Void, Never>?

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completion: @escaping (UNNotificationPresentationOptions) -> Void) {
        completion([.banner, .list, .sound])
    }

    func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
        switch call.method {
        case "status":
            center.getNotificationSettings { settings in
                let allowed = [.authorized, .provisional, .ephemeral].contains(settings.authorizationStatus)
                DispatchQueue.main.async { result(["notifications": allowed, "exact": true]) }
            }
        case "request":
            center.requestAuthorization(options: [.alert, .sound]) { _, error in
                DispatchQueue.main.async {
                    if let error = error { result(FlutterError(code: "permission", message: error.localizedDescription, details: nil)) }
                    else { result(nil) }
                }
            }
        case "notificationSettings":
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
            result(nil)
        case "checkRest", "exactSettings":
            // iOS delivers the scheduled local notification independently of Dart.
            result(nil)
        case "configure":
            guard let arguments = call.arguments as? [String: Any],
                  let settings = arguments["settings"] as? [String: Any] else {
                result(FlutterError(code: "invalid", message: "Ungültige Einstellungen.", details: nil)); return
            }
            let previous = lastConfiguration
            lastConfiguration = Task { @MainActor in
                await previous?.value
                do { try await configure(settings, arguments["pauseUntil"] as? NSNumber); result(nil) }
                catch { result(FlutterError(code: "schedule", message: error.localizedDescription, details: nil)) }
            }
        default: result(FlutterMethodNotImplemented)
        }
    }

    private func content(_ title: String, _ body: String, _ sound: Bool) -> UNMutableNotificationContent {
        let item = UNMutableNotificationContent()
        item.title = title
        item.body = body
        if sound { item.sound = .default }
        return item
    }

    @MainActor private func configure(_ settings: [String: Any], _ pauseUntil: NSNumber?) async throws {
        let permission = await center.notificationSettings()
        let existing = await center.pendingNotificationRequests()
        let owned = existing.filter { $0.identifier.hasPrefix(prefix) }
        guard [.authorized, .provisional, .ephemeral].contains(permission.authorizationStatus) else {
            center.removePendingNotificationRequests(withIdentifiers: owned.map(\.identifier))
            return
        }
        var requests: [UNNotificationRequest] = []
        for reminder in settings["reminders"] as? [[String: Any]] ?? [] {
            guard reminder["enabled"] as? Bool == true,
                  let id = reminder["id"] as? String, let title = reminder["title"] as? String,
                  let hour = reminder["hour"] as? Int, let minute = reminder["minute"] as? Int,
                  let days = reminder["days"] as? [Int] else { continue }
            // Calendar trigger with no fixed timezone: local wall-clock schedule.
            let schedule: [Int?] = days.count == 7 ? [nil] : days.map { Optional($0 % 7 + 1) }
            for weekday in schedule {
                var components = DateComponents()
                components.hour = hour; components.minute = minute; components.weekday = weekday
                let identifier = prefix + "routine." + id + "." + (weekday.map { String($0) } ?? "daily")
                requests.append(UNNotificationRequest(identifier: identifier,
                    content: content(title, "Deine RepLog-Erinnerung", reminder["sound"] as? Bool == true),
                    trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: true)))
            }
        }
        if settings["restEnabled"] as? Bool == true, let until = pauseUntil {
            let remaining = until.doubleValue / 1000 - Date().timeIntervalSince1970
            if remaining > 0 {
                requests.append(UNNotificationRequest(identifier: prefix + "rest",
                    content: content("Satzpause beendet", "Bereit für deinen nächsten Satz?", settings["restSound"] as? Bool == true),
                    trigger: UNTimeIntervalNotificationTrigger(timeInterval: max(1, remaining), repeats: false)))
            }
        }
        // iOS pending capacity: leave one slot for a future rest timer.
        let otherCount = existing.count - owned.count
        let routines = requests.filter { $0.identifier != prefix + "rest" }.count
        guard routines + otherCount <= 63, requests.count + otherCount <= 64 else {
            // Cancel stale/disabled requests even when new schedule exceeds capacity.
            let desired = Set(requests.map(\.identifier))
            center.removePendingNotificationRequests(withIdentifiers: owned.filter { !desired.contains($0.identifier) }.map(\.identifier))
            throw NSError(domain: "RepLog", code: 64, userInfo: [NSLocalizedDescriptionKey: "Zu viele iOS-Termine. Deaktiviere einige Wochentage oder Erinnerungen."])
        }
        let desired = Set(requests.map(\.identifier))
        center.removePendingNotificationRequests(withIdentifiers: owned.filter { !desired.contains($0.identifier) }.map(\.identifier))
        for request in requests { try await center.add(request) }
    }
}
