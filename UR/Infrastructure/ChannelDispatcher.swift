import Foundation

final class ChannelDispatcher: RouterDelegate {
    weak var monitor: MeetingMonitor?

    private let notificationChannel = SystemNotificationChannel()
    private let soundChannel = SoundAlarmChannel()
    private let flashChannel = ScreenFlashChannel()

    func router(_ router: EscalationRouter, shouldFire channels: [NotificationChannel], for meeting: Meeting) {
        DispatchQueue.main.async {
            for channel in channels {
                switch channel {
                case .systemNotification:
                    self.notificationChannel.fire(meeting: meeting)
                case let .sound(volume):
                    self.soundChannel.fire(volume: volume)
                case let .screenFlash(color, duration):
                    self.flashChannel.fire(
                        colorHex: color,
                        duration: duration,
                        meeting: meeting,
                        onAcknowledge: {
                            self.soundChannel.stop()
                            self.monitor?.acknowledge(meeting: meeting)
                        },
                        onSnooze: {
                            self.soundChannel.stop()
                            self.monitor?.snooze(meeting: meeting)
                        }
                    )
                case let .email(recipient, subject):
                    EmailChannel.fire(
                        to: recipient,
                        subject: subject.replacingOccurrences(of: "{title}", with: meeting.title)
                    )
                case let .phoneCall(number):
                    PhoneCallChannel.fire(number: number)
                }
            }
        }
    }
}
