import AppKit
import SwiftUI

final class ScreenFlashChannel {
    private var overlayWindows: [NSWindow] = []

    func fire(
        colorHex: String,
        duration: Double,
        meeting: Meeting,
        onAcknowledge: @escaping () -> Void,
        onSnooze: @escaping () -> Void
    ) {
        guard overlayWindows.isEmpty else { return }

        for screen in NSScreen.screens {
            let window = NSWindow(
                contentRect: screen.frame,
                styleMask: [.borderless],
                backing: .buffered,
                defer: false,
                screen: screen
            )
            window.level = .screenSaver
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
            window.isOpaque = false
            window.backgroundColor = .clear

            let view = AcknowledgmentView(
                meeting: meeting,
                colorHex: colorHex,
                onAcknowledge: {
                    self.dismiss()
                    onAcknowledge()
                },
                onSnooze: {
                    self.dismiss()
                    onSnooze()
                }
            )
            window.contentView = NSHostingView(rootView: view)
            window.makeKeyAndOrderFront(nil)
            overlayWindows.append(window)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
            guard let self, !self.overlayWindows.isEmpty else { return }
            dismiss()
            onAcknowledge()
        }
    }

    func dismiss() {
        overlayWindows.forEach { $0.orderOut(nil) }
        overlayWindows.removeAll()
    }
}
