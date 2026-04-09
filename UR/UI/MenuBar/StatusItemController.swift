import AppKit
import SwiftUI

final class StatusItemController {
    private let statusItem: NSStatusItem
    private var popover: NSPopover?
    private let monitor: MeetingMonitor
    private let policyStore: PolicyStore
    private let dispatcher: ChannelDispatcher
    private let onDismiss: (Meeting) -> Void
    private let onSnooze: (Meeting) -> Void

    init(monitor: MeetingMonitor, policyStore: PolicyStore, dispatcher: ChannelDispatcher, onDismiss: @escaping (Meeting) -> Void, onSnooze: @escaping (Meeting) -> Void) {
        self.monitor = monitor
        self.policyStore = policyStore
        self.dispatcher = dispatcher
        self.onDismiss = onDismiss
        self.onSnooze = onSnooze

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = {
            guard let url = Bundle.main.url(forResource: "icon", withExtension: "png"),
                  let img = NSImage(contentsOf: url)
            else {
                return NSImage(systemSymbolName: "bell.fill", accessibilityDescription: "UR")
            }
            img.size = NSSize(width: 18, height: 18)
            return img
        }()
        statusItem.button?.action = #selector(togglePopover)
        statusItem.button?.target = self
    }

    @objc private func togglePopover() {
        if let popover, popover.isShown {
            popover.performClose(nil)
        } else {
            let newPopover = NSPopover()
            newPopover.contentSize = NSSize(width: 300, height: 300)
            newPopover.behavior = .transient
            newPopover.contentViewController = NSHostingController(
                rootView: MenuBarView(monitor: monitor, policyStore: policyStore, dispatcher: dispatcher, onDismiss: onDismiss, onSnooze: onSnooze)
            )
            newPopover.show(relativeTo: statusItem.button!.bounds, of: statusItem.button!, preferredEdge: .minY)
            popover = newPopover
        }
    }
}
