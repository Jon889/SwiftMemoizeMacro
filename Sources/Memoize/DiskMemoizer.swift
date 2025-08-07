import Foundation

public actor DiskMemoizer<T: Codable & Sendable> {
    private var cached: T?
    private var inflight: [CheckedContinuation<T, Never>] = []
    private let url: URL

    public init(location: MemoizeLocation) {
		self.url = MemoizeDiskConfig.baseURL.appendingPathComponent(location.diskLocation)

        if let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(T.self, from: data) {
            self.cached = decoded
        }
    }

    public func getOrCreate(create: @escaping () async throws -> T) async rethrows -> T {
        if let cached { return cached }

        if !inflight.isEmpty {
            return await withCheckedContinuation { inflight.append($0) }
        }

        inflight = []
        let result = try await create()
        cached = result

        if let data = try? JSONEncoder().encode(result) {
            try? data.write(to: url)
        }

        for c in inflight {
            c.resume(returning: result)
        }

        inflight.removeAll()
        return result
    }
}
