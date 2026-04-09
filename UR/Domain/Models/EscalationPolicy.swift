import Foundation

struct EscalationPolicy: Equatable, Codable {
    var steps: [EscalationStep]
    var repeatLastStep: Bool
    var advanceNoticeInterval: TimeInterval
}

struct EscalationStep: Equatable, Codable {
    var delayFromPrevious: TimeInterval
    var channels: [NotificationChannel]
}

enum NotificationChannel: Equatable, Codable {
    case systemNotification
    case sound(volume: Float)
    case screenFlash(color: String, durationSeconds: Double)
    case email(to: String, subject: String)
    case phoneCall(number: String)
}

extension EscalationPolicy {
    static let `default` = EscalationPolicy(
        steps: [
            EscalationStep(delayFromPrevious: 0, channels: [.systemNotification, .sound(volume: 0.7)]),
            EscalationStep(delayFromPrevious: 60, channels: [.systemNotification, .sound(volume: 1.0)]),
            EscalationStep(delayFromPrevious: 120, channels: [.screenFlash(color: "#FF3B30", durationSeconds: 10)]),
            EscalationStep(delayFromPrevious: 180, channels: [.email(to: "", subject: "MISSED: {title}")]),
            EscalationStep(delayFromPrevious: 240, channels: [.phoneCall(number: "")])
        ],
        repeatLastStep: false,
        advanceNoticeInterval: 5 * 60
    )
}
