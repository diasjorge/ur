import UserNotifications

final class SystemNotificationChannel {
    func fire(meeting: Meeting, hardMode: Bool) {
        let content = UNMutableNotificationContent()
        content.title = "Meeting Starting"
        content.body = meeting.title
        content.sound = .default
        content.categoryIdentifier = hardMode ? "MEETING_REMINDER_HARD" : "MEETING_REMINDER"
        content.userInfo = ["meetingId": meeting.id]

        let request = UNNotificationRequest(
            identifier: "reminder-\(meeting.id)-\(Date().timeIntervalSince1970)",
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request) { error in
            if let error { print("[UR] Notification delivery error: \(error)") }
        }
    }
}
