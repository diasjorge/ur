import EventKit
import ServiceManagement
import SwiftUI

struct SettingsView: View {
    var policyStore: PolicyStore
    var adapter: EventKitAdapter

    private var advanceNoticeLabel: String {
        let minutes = Int(policyStore.globalPolicy.advanceNoticeInterval / 60)
        return minutes == 0 ? "at start" : "\(minutes) min before"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Escalation Policy")
                    .font(.title2.bold())

                HStack {
                    Text("Alert me")
                    Slider(
                        value: Binding(
                            get: { policyStore.globalPolicy.advanceNoticeInterval / 60 },
                            set: { policyStore.globalPolicy.advanceNoticeInterval = $0 * 60 }
                        ),
                        in: 0 ... 30,
                        step: 1
                    )
                    Text(advanceNoticeLabel)
                        .frame(width: 90, alignment: .trailing)
                        .monospacedDigit()
                }

                Divider()

                Text("Escalation Steps")
                    .font(.headline)

                VStack(spacing: 4) {
                    ForEach(Array(policyStore.globalPolicy.steps.enumerated()), id: \.offset) { index, step in
                        StepRowView(step: step, index: index)
                    }
                }

                Divider()

                ContactInfoView(policyStore: policyStore)

                if !adapter.calendars.isEmpty {
                    Divider()
                    CalendarPickerView(policyStore: policyStore, calendars: adapter.calendars)
                }

                Divider()

                LaunchAtLoginView()
            }
            .padding(24)
        }
        .frame(width: 500, height: 520)
    }
}

private struct StepRowView: View {
    let step: EscalationStep
    let index: Int

    var body: some View {
        HStack(alignment: .top) {
            Text("Step \(index + 1)")
                .font(.callout.bold())
                .frame(width: 56, alignment: .leading)
            Text(channelsSummary)
                .font(.callout)
                .foregroundStyle(.secondary)
            Spacer()
            if index > 0 {
                Text("+\(formattedDelay)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 3)
    }

    private var channelsSummary: String {
        step.channels.map { channel in
            switch channel {
            case .systemNotification: "Notification"
            case let .sound(volume): "Sound (\(Int(volume * 100))%)"
            case .screenFlash: "Screen Flash"
            case .email: "Email"
            case .phoneCall: "Phone Call"
            }
        }.joined(separator: " + ")
    }

    private var formattedDelay: String {
        let seconds = Int(step.delayFromPrevious)
        return seconds >= 60 ? "\(seconds / 60)m" : "\(seconds)s"
    }
}

private struct ContactInfoView: View {
    var policyStore: PolicyStore

    @State private var emailTo = ""
    @State private var phoneNumber = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Contact Info")
                .font(.headline)

            HStack {
                Text("Email")
                    .frame(width: 80, alignment: .trailing)
                    .foregroundStyle(.secondary)
                TextField("you@example.com", text: $emailTo)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: emailTo) { _, value in
                        updateEmailStep(to: value)
                    }
            }

            HStack {
                Text("Phone")
                    .frame(width: 80, alignment: .trailing)
                    .foregroundStyle(.secondary)
                TextField("+1 555 000 0000", text: $phoneNumber)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: phoneNumber) { _, value in
                        updatePhoneStep(to: value)
                    }
            }
        }
        .onAppear { loadContactInfo() }
    }

    private func loadContactInfo() {
        for step in policyStore.globalPolicy.steps {
            for channel in step.channels {
                if case let .email(to, _) = channel { emailTo = to }
                if case let .phoneCall(number) = channel { phoneNumber = number }
            }
        }
    }

    private func updateEmailStep(to value: String) {
        for stepIndex in policyStore.globalPolicy.steps.indices {
            for channelIndex in policyStore.globalPolicy.steps[stepIndex].channels.indices {
                if case let .email(_, subject) = policyStore.globalPolicy.steps[stepIndex].channels[channelIndex] {
                    policyStore.globalPolicy.steps[stepIndex].channels[channelIndex] = .email(to: value, subject: subject)
                }
            }
        }
    }

    private func updatePhoneStep(to value: String) {
        for stepIndex in policyStore.globalPolicy.steps.indices {
            for channelIndex in policyStore.globalPolicy.steps[stepIndex].channels.indices {
                if case .phoneCall = policyStore.globalPolicy.steps[stepIndex].channels[channelIndex] {
                    policyStore.globalPolicy.steps[stepIndex].channels[channelIndex] = .phoneCall(number: value)
                }
            }
        }
    }
}

private struct LaunchAtLoginView: View {
    @State private var isEnabled = SMAppService.mainApp.status == .enabled

    var body: some View {
        Toggle("Launch at Login", isOn: $isEnabled)
            .onChange(of: isEnabled) { _, enabled in
                do {
                    if enabled {
                        try SMAppService.mainApp.register()
                    } else {
                        try SMAppService.mainApp.unregister()
                    }
                } catch {
                    isEnabled = SMAppService.mainApp.status == .enabled
                }
            }
    }
}

private struct CalendarPickerView: View {
    var policyStore: PolicyStore
    let calendars: [EKCalendar]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Calendars")
                .font(.headline)

            ForEach(calendars, id: \.calendarIdentifier) { calendar in
                Toggle(isOn: Binding(
                    get: { !policyStore.excludedCalendarIDs.contains(calendar.calendarIdentifier) },
                    set: { isOn in
                        if isOn {
                            policyStore.excludedCalendarIDs.remove(calendar.calendarIdentifier)
                        } else {
                            policyStore.excludedCalendarIDs.insert(calendar.calendarIdentifier)
                        }
                    }
                )) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color(nsColor: calendar.color))
                            .frame(width: 10, height: 10)
                        Text(calendar.title)
                    }
                }
            }
        }
    }
}
