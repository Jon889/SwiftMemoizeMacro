import Foundation

public actor InMemoryMemoizer<T: Sendable> {
    private var cached: T?
    private var inflight: [CheckedContinuation<T, Never>] = []
	private var isCreating = false

    public init() {}

    public func getOrCreate(create: @escaping () async throws -> T) async rethrows -> T {
        if let cached { return cached }

        if isCreating {
            return await withCheckedContinuation {
				if let cached { // the creation might have finished in the await above
					$0.resume(returning: cached)
				} else {
					inflight.append($0)
				}
			}
        }

        isCreating = true
        let result = try await create()
        cached = result
		isCreating = false

        for c in inflight {
            c.resume(returning: result)
        }

        inflight.removeAll()
        return result
    }
}
