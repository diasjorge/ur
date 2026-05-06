import AppKit
import UserNotifications

final class AppDelegate: NSObject, NSApplicationDelegate {
    let policyStore = PolicyStore()

    private var statusController: StatusItemController!
    private var monitor: MeetingMonitor!
    private var router: EscalationRouter!
    var dispatcher: ChannelDispatcher!
    let eventKitAdapter = EventKitAdapter()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        router = EscalationRouter()
        dispatcher = ChannelDispatcher()
        monitor = MeetingMonitor(adapter: eventKitAdapter, router: router, policyStore: policyStore)

        router.delegate = dispatcher
        dispatcher.monitor = monitor
        dispatcher.policyStore = policyStore

        statusController = StatusItemController(
            monitor: monitor,
            policyStore: policyStore,
            dispatcher: dispatcher,
            onDismiss: { [weak self] meeting in self?.dispatcher.handleAcknowledge(meetingId: meeting.id) },
            onSnooze: { [weak self] meeting in self?.dispatcher.handleSnooze(meetingId: meeting.id) }
        )

        UNUserNotificationCenter.current().delegate = self

        let acknowledgeAction = UNNotificationAction(identifier: "ACKNOWLEDGE", title: "I'm Joining", options: [])
        let snoozeAction = UNNotificationAction(identifier: "SNOOZE", title: "Snooze 5 min", options: [])
        let category = UNNotificationCategory(identifier: "MEETING_REMINDER", actions: [acknowledgeAction, snoozeAction], intentIdentifiers: [], options: [])
        let hardModeCategory = UNNotificationCategory(identifier: "MEETING_REMINDER_HARD", actions: [], intentIdentifiers: [], options: [])
        UNUserNotificationCenter.current().setNotificationCategories([category, hardModeCategory])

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

extension AppDelegate: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let meetingId = response.notification.request.content.userInfo["meetingId"] as? String ?? ""
        switch response.actionIdentifier {
        case "ACKNOWLEDGE":
            dispatcher.handleAcknowledge(meetingId: meetingId)
        case "SNOOZE":
            dispatcher.handleSnooze(meetingId: meetingId)
        default:
            break
        }
        completionHandler()
    }
}
