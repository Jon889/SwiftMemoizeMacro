import Foundation

public actor DiskMemoizer<T: Codable & Sendable> {
    private var cached: T?
    private var inflight: [CheckedContinuation<T, Never>] = []
    private let url: URL
	private var isCreating = false

    public init(location: MemoizeLocation) {
		self.url = MemoizeDiskConfig.baseURL.appendingPathComponent(location.diskLocation)

        if let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(T.self, from: data) {
            self.cached = decoded
        }
    }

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

        if let data = try? JSONEncoder().encode(result) {
			try? FileManager.default.createDirectory(at: MemoizeDiskConfig.baseURL, withIntermediateDirectories: true)
            try? data.write(to: url)
        }

        for c in inflight {
            c.resume(returning: result)
        }

        inflight.removeAll()
        return result
    }
}
