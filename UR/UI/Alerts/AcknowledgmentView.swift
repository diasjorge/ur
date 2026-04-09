import SwiftUI

struct AcknowledgmentView: View {
    let meeting: Meeting
    let colorHex: String
    let onAcknowledge: () -> Void
    let onSnooze: () -> Void

    var body: some View {
        ZStack {
            Color(hex: colorHex)
                .opacity(0.92)
                .ignoresSafeArea()

            VStack(spacing: 32) {
                Image(systemName: "bell.fill")
                    .font(.system(size: 72, weight: .bold))
                    .foregroundColor(.white)
                    .symbolEffect(.pulse, options: .repeating)

                VStack(spacing: 8) {
                    Text(meeting.title)
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text(meeting.startDate, style: .relative)
                        .font(.title2)
                        .foregroundColor(.white.opacity(0.8))
                }

                HStack(spacing: 16) {
                    Button("Snooze 5 min") {
                        onSnooze()
                    }
                    .buttonStyle(FlashButtonStyle(primary: false))

                    Button("I'm joining") {
                        onAcknowledge()
                    }
                    .keyboardShortcut(.return, modifiers: [])
                    .buttonStyle(FlashButtonStyle(primary: true))
                }
            }
            .padding(48)
        }
    }
}

private struct FlashButtonStyle: ButtonStyle {
    let primary: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title2.bold())
            .padding(.horizontal, 32)
            .padding(.vertical, 16)
            .background(primary ? Color.white : Color.white.opacity(0.2))
            .foregroundColor(primary ? Color(hex: "#FF3B30") : .white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}
