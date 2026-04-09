@testable import UR
import XCTest

final class PolicyStoreTests: XCTestCase {
    func testGlobalPolicyIsDefault() {
        let store = PolicyStore()
        let meeting = Meeting(id: "1", title: "Test", startDate: .now, endDate: .now.addingTimeInterval(3600), calendarName: "Work")
        XCTAssertEqual(store.policy(for: meeting), .default)
    }

    func testPerMeetingOverrideTakesPrecedence() {
        let store = PolicyStore()
        let meeting = Meeting(id: "2", title: "VIP", startDate: .now, endDate: .now.addingTimeInterval(3600), calendarName: "Work")
        let custom = EscalationPolicy(
            steps: [EscalationStep(delayFromPrevious: 0, channels: [.screenFlash(color: "#000000", durationSeconds: 30)])],
            repeatLastStep: true,
            advanceNoticeInterval: 10 * 60
        )
        store.setOverride(custom, for: meeting)
        XCTAssertEqual(store.policy(for: meeting), custom)
    }

    func testRemoveOverrideFallsBackToGlobal() {
        let store = PolicyStore()
        let meeting = Meeting(id: "3", title: "Demo", startDate: .now, endDate: .now.addingTimeInterval(3600), calendarName: "Work")
        let custom = EscalationPolicy(
            steps: [EscalationStep(delayFromPrevious: 0, channels: [.systemNotification])],
            repeatLastStep: false,
            advanceNoticeInterval: 60
        )
        store.setOverride(custom, for: meeting)
        store.removeOverride(for: meeting)
        XCTAssertEqual(store.policy(for: meeting), store.globalPolicy)
    }
}
