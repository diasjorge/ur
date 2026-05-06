import Foundation

enum ChallengeWord {
    private static let words = [
        "sunrise", "blanket", "coffee", "mountain", "bridge",
        "lantern", "window", "garden", "thunder", "compass",
        "anchor", "breeze", "candle", "harbor", "meadow",
        "forest", "silver", "planet", "marble", "voyage"
    ]

    static func random() -> String {
        words.randomElement()!
    }
}
