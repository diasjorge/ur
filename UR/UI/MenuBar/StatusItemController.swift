import AppKit
import SwiftUI

final class StatusItemController {
    private let statusItem: NSStatusItem
    private var popover: NSPopover?
    private let monitor: MeetingMonitor
    private let policyStore: PolicyStore
    private let onDismiss: (Meeting) -> Void

    init(monitor: MeetingMonitor, policyStore: PolicyStore, onDismiss: @escaping (Meeting) -> Void) {
        self.monitor = monitor
        self.policyStore = policyStore
        self.onDismiss = onDismiss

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
                rootView: MenuBarView(monitor: monitor, policyStore: policyStore, onDismiss: onDismiss)
            )
            newPopover.show(relativeTo: statusItem.button!.bounds, of: statusItem.button!, preferredEdge: .minY)
            popover = newPopover
        }
    }
}
