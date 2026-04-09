import AppKit

enum PhoneCallChannel {
    static func fire(number: String) {
        let digits = number.filter { $0.isNumber || $0 == "+" }
        guard !digits.isEmpty, let url = URL(string: "tel:\(digits)") else { return }
        NSWorkspace.shared.open(url)
    }
}
