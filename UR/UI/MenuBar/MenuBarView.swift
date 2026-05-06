import SwiftUI

struct MenuBarView: View {
    let monitor: MeetingMonitor
    let policyStore: PolicyStore
    let dispatcher: ChannelDispatcher
    let onDismiss: (Meeting) -> Void
    let onSnooze: (Meeting) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Reminder")
                    .font(.headline)
                Spacer()
                Text(statusText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.top, 12)
            .padding(.bottom, 8)

            Divider()

            if monitor.upcomingMeetings.isEmpty {
                Text("No upcoming meetings")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding(12)
            } else {
                ForEach(monitor.upcomingMeetings) { meeting in
                    MeetingRowView(
                        meeting: meeting,
                        isAlarming: dispatcher.alarmingMeetingId == meeting.id,
                        hardMode: policyStore.hardModeEnabled,
                        onDismiss: { onDismiss(meeting) },
                        onSnooze: { onSnooze(meeting) }
                    )
                    Divider().padding(.leading, 12)
                }
            }

            Divider()

            HStack {
                SettingsLink {
                    Text("Settings...")
                }
                .buttonStyle(.plain)
                .simultaneousGesture(TapGesture().onEnded {
                    NSApp.activate(ignoringOtherApps: true)
                })

                Spacer()

                Button("Quit") { NSApp.terminate(nil) }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
            }
            .padding(12)
        }
        .frame(width: 300)
    }

    private var statusText: String {
        monitor.upcomingMeetings.isEmpty
            ? "All clear"
            : "\(monitor.upcomingMeetings.count) upcoming"
    }
}

private struct MeetingRowView: View {
    let meeting: Meeting
    let isAlarming: Bool
    let hardMode: Bool
    let onDismiss: () -> Void
    let onSnooze: () -> Void

    @State private var typedText = ""
    @State private var challenge = ChallengeWord.random()

    private var isMatch: Bool {
        typedText.trimmingCharacters(in: .whitespaces)
            .caseInsensitiveCompare(challenge) == .orderedSame
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(meeting.title)
                        .font(.callout.bold())
                        .lineLimit(1)
                    Text(meeting.startDate, style: .relative)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if !isAlarming {
                    Button("Dismiss") { onDismiss() }
                        .buttonStyle(.borderless)
                        .font(.caption)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 8)

            if isAlarming, hardMode {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Type \"\(challenge)\" to dismiss")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("", text: $typedText)
                        .textFieldStyle(.roundedBorder)
                        .controlSize(.small)
                        .onSubmit { if isMatch { onDismiss() } }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
            } else if isAlarming {
                HStack(spacing: 8) {
                    Button("Snooze 5 min") { onSnooze() }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    Button("Stop Alarm") { onDismiss() }
                        .buttonStyle(.borderedProminent)
                        .tint(.red)
                        .controlSize(.small)
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
            }
        }
    }
}
