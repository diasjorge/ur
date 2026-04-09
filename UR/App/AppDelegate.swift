import AppKit
import UserNotifications

final class AppDelegate: NSObject, NSApplicationDelegate {
    let policyStore = PolicyStore()

    private var statusController: StatusItemController!
    private var monitor: MeetingMonitor!
    private var router: EscalationRouter!
    private var dispatcher: ChannelDispatcher!
    let eventKitAdapter = EventKitAdapter()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        router = EscalationRouter()
        dispatcher = ChannelDispatcher()
        monitor = MeetingMonitor(adapter: eventKitAdapter, router: router, policyStore: policyStore)

        router.delegate = dispatcher
        dispatcher.monitor = monitor

        statusController = StatusItemController(monitor: monitor, policyStore: policyStore)

        Task { @MainActor in
            try? await eventKitAdapter.requestAccess()
            try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
            monitor.start()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        monitor?.stop()
    }
}
