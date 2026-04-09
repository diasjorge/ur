import UserNotifications

final class SystemNotificationChannel {
    func fire(meeting: Meeting) {
        let content = UNMutableNotificationContent()
        content.title = "Meeting Starting"
        content.body = meeting.title
        content.sound = .defaultCritical
        content.categoryIdentifier = "MEETING_REMINDER"
        content.userInfo = ["meetingId": meeting.id]

        let request = UNNotificationRequest(
            identifier: "reminder-\(meeting.id)-\(Date().timeIntervalSince1970)",
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request)
    }
}
