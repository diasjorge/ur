import Foundation
import Observation

@Observable
final class PolicyStore {
    var globalPolicy: EscalationPolicy = .default {
        didSet { save() }
    }

    var excludedCalendarIDs: Set<String> = [] {
        didSet { save() }
    }

    var hardModeEnabled: Bool = false {
        didSet { save() }
    }

    private var overrides: [String: EscalationPolicy] = [:] {
        didSet { save() }
    }

    init() {
        load()
    }

    func policy(for meeting: Meeting) -> EscalationPolicy {
        overrides[meeting.id] ?? globalPolicy
    }

    func setOverride(_ policy: EscalationPolicy, for meeting: Meeting) {
        overrides[meeting.id] = policy
    }

    func removeOverride(for meeting: Meeting) {
        overrides.removeValue(forKey: meeting.id)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: "ur.policyStore"),
              let stored = try? JSONDecoder().decode(Stored.self, from: data)
        else { return }
        globalPolicy = stored.globalPolicy
        excludedCalendarIDs = stored.excludedCalendarIDs
        overrides = stored.overrides
        hardModeEnabled = stored.hardModeEnabled ?? false
    }

    private func save() {
        let stored = Stored(globalPolicy: globalPolicy, excludedCalendarIDs: excludedCalendarIDs, overrides: overrides, hardModeEnabled: hardModeEnabled)
        if let data = try? JSONEncoder().encode(stored) {
            UserDefaults.standard.set(data, forKey: "ur.policyStore")
        }
    }
}

private struct Stored: Codable {
    var globalPolicy: EscalationPolicy
    var excludedCalendarIDs: Set<String>
    var overrides: [String: EscalationPolicy]
    var hardModeEnabled: Bool?
}
