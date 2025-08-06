import Memoize

struct StationProvider {
    @Memoize
    func getStation() async -> [String] {
        try? await Task.sleep(for: .seconds(5))
        return ["Hi"]
    }
}
