import Foundation

final class EscalationRouter {
    weak var delegate: RouterDelegate?

    private var activeItems: [String: [DispatchWorkItem]] = [:]
    private let lock = NSLock()

    func start(meeting: Meeting, policy: EscalationPolicy, token: AcknowledgmentToken) {
        guard !policy.steps.isEmpty else { return }

        var allSteps = policy.steps
        if policy.repeatLastStep, let last = policy.steps.last {
            allSteps += Array(repeating: last, count: 3)
        }

        var workItems: [DispatchWorkItem] = []
        var delay: TimeInterval = 0

        for step in allSteps {
            delay += step.delayFromPrevious
            let channels = step.channels
            let item = DispatchWorkItem { [weak self, weak token] in
                guard let self, !(token?.isAcknowledged ?? true) else { return }
                delegate?.router(self, shouldFire: channels, for: meeting)
            }
            workItems.append(item)
            DispatchQueue.global(qos: .userInteractive).asyncAfter(deadline: .now() + delay, execute: item)
        }

        lock.lock()
        activeItems[meeting.id] = workItems
        lock.unlock()

        token.register { [weak self] in
            workItems.forEach { $0.cancel() }
            guard let self else { return }
            lock.lock()
            activeItems.removeValue(forKey: meeting.id)
            lock.unlock()
        }
    }

    func cancel(meetingId: String) {
        lock.lock()
        activeItems[meetingId]?.forEach { $0.cancel() }
        activeItems.removeValue(forKey: meetingId)
        lock.unlock()
    }
}
