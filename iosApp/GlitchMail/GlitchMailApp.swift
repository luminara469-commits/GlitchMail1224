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
        application.setMinimumBackgroundFetchInterval(UIApplication.backgroundFetchIntervalMinimum)
        return true
    }

    func application(
        _ application: UIApplication,
        performFetchWithCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
    ) {
        if let vm = viewModel {
            Task { @MainActor in
                vm.performBackgroundFetch(completion: completionHandler)
            }
        } else {
            completionHandler(.noData)
        }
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
        completionHandler([.banner, .list, .sound, .badge])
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
    @Environment(\.scenePhase) private var scenePhase
    @UIApplicationDelegateAdaptor(GlitchAppDelegate.self) private var appDelegate
    @StateObject private var vm = AppViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(vm: vm)
                .preferredColorScheme(vm.preferredScheme)
                .onAppear {
                    appDelegate.viewModel = vm
                }
                .onChange(of: scenePhase) { phase in
                    if phase == .active {
                        vm.refreshOnResume()
                    }
                }
                .onOpenURL { url in
                    vm.handleIncomingURL(url)
                }
        }
    }
}
