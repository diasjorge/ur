import SwiftUI

@main
struct URApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            SettingsView(policyStore: appDelegate.policyStore, adapter: appDelegate.eventKitAdapter)
        }
    }
}
