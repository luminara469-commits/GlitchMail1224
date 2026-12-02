import SwiftUI
import UserNotifications

// UNIVERSAL MOBILE APP FACTORY — APPLE IOS NATIVE (SWIFTUI)
// BY: FAIZ_FAHMI_ID

final class GlitchAppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    weak var viewModel: AppViewModel?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        center.requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            if granted {
                DispatchQueue.main.async {
                    application.registerForRemoteNotifications()
                }
            }
        }
        return true
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let hex = deviceToken.map { String(format: "%02x", $0) }.joined()
        Task { @MainActor [weak self] in
            self?.viewModel?.onDevicePushToken(hex)
        }
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .badge])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        if let urlStr = userInfo["url"] as? String, !urlStr.isEmpty {
            Task { @MainActor [weak self] in
                self?.viewModel?.openFromPush(urlStr)
            }
        }
        completionHandler()
    }
}

@main
struct GlitchMailApp: App {
    @UIApplicationDelegateAdaptor(GlitchAppDelegate.self) private var appDelegate
    @StateObject private var vm = AppViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(vm: vm)
                .preferredColorScheme(vm.preferredScheme)
                .onAppear {
                    appDelegate.viewModel = vm
                }
                .onOpenURL { url in
                    vm.handleIncomingURL(url)
                }
        }
    }
}
