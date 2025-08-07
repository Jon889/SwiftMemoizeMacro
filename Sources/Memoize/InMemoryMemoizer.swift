import Foundation

public actor InMemoryMemoizer<T: Sendable> {
    private var cached: T?
    private var inflight: [CheckedContinuation<T, Never>] = []

    public init() {}

    public func getOrCreate(create: @escaping () async throws -> T) async rethrows -> T {
        if let cached { return cached }

        if !inflight.isEmpty {
            return await withCheckedContinuation { inflight.append($0) }
        }

        inflight = []
        let result = try await create()
        cached = result

        for c in inflight {
            c.resume(returning: result)
        }

        inflight.removeAll()
        return result
    }
}
