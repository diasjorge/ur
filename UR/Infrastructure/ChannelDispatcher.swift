import Foundation
import Observation

@Observable
final class ChannelDispatcher: RouterDelegate {
    weak var monitor: MeetingMonitor?
    var policyStore: PolicyStore?
    private(set) var alarmingMeetingId: String?

    private let notificationChannel = SystemNotificationChannel()
    private let soundChannel = SoundAlarmChannel()
    private let flashChannel = ScreenFlashChannel()

    func handleAcknowledge(meetingId: String) {
        if alarmingMeetingId == meetingId { alarmingMeetingId = nil }
        soundChannel.stop()
        if let meeting = monitor?.upcomingMeetings.first(where: { $0.id == meetingId }) {
            monitor?.acknowledge(meeting: meeting)
        }
    }

    func handleSnooze(meetingId: String) {
        if alarmingMeetingId == meetingId { alarmingMeetingId = nil }
        soundChannel.stop()
        if let meeting = monitor?.upcomingMeetings.first(where: { $0.id == meetingId }) {
            monitor?.snooze(meeting: meeting)
        }
    }

    func router(_ router: EscalationRouter, shouldFire channels: [NotificationChannel], for meeting: Meeting) {
        DispatchQueue.main.async {
            for channel in channels {
                switch channel {
                case .systemNotification:
                    self.notificationChannel.fire(meeting: meeting, hardMode: self.policyStore?.hardModeEnabled ?? false)
                case let .sound(volume):
                    self.alarmingMeetingId = meeting.id
                    self.soundChannel.fire(volume: volume)
                case let .screenFlash(color, duration):
                    self.flashChannel.fire(
                        colorHex: color,
                        duration: duration,
                        meeting: meeting,
                        hardMode: self.policyStore?.hardModeEnabled ?? false,
                        onAcknowledge: {
                            self.alarmingMeetingId = nil
                            self.soundChannel.stop()
                            self.monitor?.acknowledge(meeting: meeting)
                        },
                        onSnooze: {
                            self.alarmingMeetingId = nil
                            self.soundChannel.stop()
                            self.monitor?.snooze(meeting: meeting)
                        }
                    )
                }
            }
        }
    }
}
