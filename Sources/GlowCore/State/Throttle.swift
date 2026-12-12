/// Sends the first change at once, then at most one merged change per target's minimum interval.
@MainActor
final class Throttle {
    private var pending: [ControlTarget: StatePatch] = [:]
    private var nextAllowed: [ControlTarget: ContinuousClock.Instant] = [:]

    func submit(
        _ patch: StatePatch,
        to target: ControlTarget,
        send: @escaping @MainActor (StatePatch) async -> Void
    ) {
        if let queued = pending[target] {
            pending[target] = queued.merging(patch)
            return
        }
        pending[target] = patch
        let wait = (nextAllowed[target] ?? .now) - .now
        Task {
            if wait > .zero { try? await Task.sleep(for: wait) }
            guard let merged = pending.removeValue(forKey: target) else { return }
            nextAllowed[target] = .now + target.minimumInterval
            await send(merged)
        }
    }
}
