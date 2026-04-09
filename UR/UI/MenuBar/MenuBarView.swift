import SwiftUI

struct MenuBarView: View {
    let monitor: MeetingMonitor
    let policyStore: PolicyStore
    let onDismiss: (Meeting) -> Void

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
                    MeetingRowView(meeting: meeting) {
                        onDismiss(meeting)
                    }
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
    let onDismiss: () -> Void

    var body: some View {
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
            Button("Dismiss") { onDismiss() }
                .buttonStyle(.borderless)
                .font(.caption)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}
