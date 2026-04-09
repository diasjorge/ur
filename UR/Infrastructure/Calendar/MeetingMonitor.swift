import EventKit
import Foundation
import Observation

@Observable
final class MeetingMonitor {
    var upcomingMeetings: [Meeting] = []

    private let adapter: EventKitAdapter
    private let router: EscalationRouter
    private let policyStore: PolicyStore
    private var pollingTimer: Timer?
    private var storeObserver: NSObjectProtocol?
    private var activeTokens: [String: AcknowledgmentToken] = [:]
    private var scheduledMeetingIds: Set<String> = []
    private var scheduledAlarmDates: Set<Date> = []
    private var startedAt: Date?

    let pollInterval: TimeInterval = 60
    let lookAheadWindow: TimeInterval = 8 * 60 * 60

    init(adapter: EventKitAdapter, router: EscalationRouter, policyStore: PolicyStore) {
        self.adapter = adapter
        self.router = router
        self.policyStore = policyStore
    }

    func start() {
        startedAt = Date()
        tick()
        pollingTimer = Timer.scheduledTimer(withTimeInterval: pollInterval, repeats: true) { [weak self] _ in
            self?.tick()
        }
        storeObserver = NotificationCenter.default.addObserver(
            forName: .EKEventStoreChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.tick()
        }
    }

    func stop() {
        pollingTimer?.invalidate()
        pollingTimer = nil
        if let storeObserver {
            NotificationCenter.default.removeObserver(storeObserver)
        }
        storeObserver = nil
    }

    private func tick() {
        let meetings = adapter.fetchUpcomingMeetings(within: lookAheadWindow, excludingCalendarIDs: policyStore.excludedCalendarIDs)
        upcomingMeetings = meetings

        let now = Date()
        for meeting in meetings {
            guard !scheduledMeetingIds.contains(meeting.id) else { continue }
            scheduledMeetingIds.insert(meeting.id)

            guard !scheduledAlarmDates.contains(meeting.startDate) else { continue }
            scheduledAlarmDates.insert(meeting.startDate)

            let policy = policyStore.policy(for: meeting)
            let triggerDate = meeting.startDate.addingTimeInterval(-policy.advanceNoticeInterval)

            if triggerDate <= now {
                // On cold start, skip meetings that have already begun
                if let startedAt, meeting.startDate < startedAt { continue }
                startEscalation(for: meeting, policy: policy)
            } else {
                let delay = triggerDate.timeIntervalSinceNow
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                    self?.startEscalation(for: meeting, policy: policy)
                }
            }
        }
    }

    private func startEscalation(for meeting: Meeting, policy: EscalationPolicy) {
        let token = AcknowledgmentToken()
        activeTokens[meeting.id] = token
        router.start(meeting: meeting, policy: policy, token: token)
    }

    func acknowledge(meeting: Meeting) {
        activeTokens[meeting.id]?.acknowledge()
        activeTokens.removeValue(forKey: meeting.id)
        scheduledMeetingIds.remove(meeting.id)
        upcomingMeetings.removeAll { $0.id == meeting.id }
    }

    func snooze(meeting: Meeting, minutes: Double = 5) {
        activeTokens[meeting.id]?.acknowledge()
        activeTokens.removeValue(forKey: meeting.id)
        scheduledMeetingIds.remove(meeting.id)

        DispatchQueue.main.asyncAfter(deadline: .now() + minutes * 60) { [weak self] in
            guard let self else { return }
            var policy = policyStore.policy(for: meeting)
            policy.advanceNoticeInterval = 0
            startEscalation(for: meeting, policy: policy)
        }
    }
}
