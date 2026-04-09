import UserNotifications

final class SystemNotificationChannel {
    func fire(meeting: Meeting) {
        let content = UNMutableNotificationContent()
        content.title = "Meeting Starting"
        content.body = meeting.title
        content.sound = .defaultCritical

        let request = UNNotificationRequest(
            identifier: "reminder-\(meeting.id)-\(Date().timeIntervalSince1970)",
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request)
    }
}
