import AppKit

enum EmailChannel {
    static func fire(to recipient: String, subject: String) {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = recipient
        components.queryItems = [URLQueryItem(name: "subject", value: subject)]
        if let url = components.url {
            NSWorkspace.shared.open(url)
        }
    }
}
