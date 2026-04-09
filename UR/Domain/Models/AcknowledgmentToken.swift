import Foundation

final class AcknowledgmentToken {
    private(set) var isAcknowledged = false
    private var cancellationHandler: (() -> Void)?

    func register(cancellationHandler: @escaping () -> Void) {
        self.cancellationHandler = cancellationHandler
    }

    func acknowledge() {
        guard !isAcknowledged else { return }
        isAcknowledged = true
        cancellationHandler?()
        cancellationHandler = nil
    }
}
