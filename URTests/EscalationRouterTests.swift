@testable import UR
import XCTest

final class MockDelegate: RouterDelegate {
    var fired: [(channels: [NotificationChannel], meeting: Meeting)] = []

    func router(_ router: EscalationRouter, shouldFire channels: [NotificationChannel], for meeting: Meeting) {
        DispatchQueue.main.async {
            self.fired.append((channels, meeting))
        }
    }
}

final class EscalationRouterTests: XCTestCase {
    var router: EscalationRouter!
    var delegate: MockDelegate!

    override func setUp() {
        router = EscalationRouter()
        delegate = MockDelegate()
        router.delegate = delegate
    }

    func testStepsFireInOrder() {
        let meeting = Meeting(id: "1", title: "Standup", startDate: .now, endDate: .now.addingTimeInterval(1800), calendarName: "Work")
        let policy = EscalationPolicy(
            steps: [
                EscalationStep(delayFromPrevious: 0, channels: [.systemNotification]),
                EscalationStep(delayFromPrevious: 0.05, channels: [.sound(volume: 1.0)])
            ],
            repeatLastStep: false,
            advanceNoticeInterval: 0
        )
        router.start(meeting: meeting, policy: policy, token: AcknowledgmentToken())

        let expectation = expectation(description: "Both steps fire")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            XCTAssertEqual(self.delegate.fired.count, 2)
            XCTAssertEqual(self.delegate.fired[0].channels, [.systemNotification])
            XCTAssertEqual(self.delegate.fired[1].channels, [.sound(volume: 1.0)])
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
    }

    func testAcknowledgmentStopsEscalation() {
        let meeting = Meeting(id: "2", title: "Planning", startDate: .now, endDate: .now.addingTimeInterval(1800), calendarName: "Work")
        let policy = EscalationPolicy(
            steps: [
                EscalationStep(delayFromPrevious: 0, channels: [.systemNotification]),
                EscalationStep(delayFromPrevious: 0.2, channels: [.sound(volume: 1.0)])
            ],
            repeatLastStep: false,
            advanceNoticeInterval: 0
        )
        let token = AcknowledgmentToken()
        router.start(meeting: meeting, policy: policy, token: token)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            token.acknowledge()
        }

        let expectation = expectation(description: "Only first step fires")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            XCTAssertEqual(self.delegate.fired.count, 1)
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
    }

    func testCancelByMeetingId() {
        let meeting = Meeting(id: "3", title: "Retro", startDate: .now, endDate: .now.addingTimeInterval(1800), calendarName: "Work")
        let policy = EscalationPolicy(
            steps: [
                EscalationStep(delayFromPrevious: 0.1, channels: [.systemNotification])
            ],
            repeatLastStep: false,
            advanceNoticeInterval: 0
        )
        router.start(meeting: meeting, policy: policy, token: AcknowledgmentToken())
        router.cancel(meetingId: meeting.id)

        let expectation = expectation(description: "No steps fire after cancel")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            XCTAssertEqual(self.delegate.fired.count, 0)
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
    }
}
