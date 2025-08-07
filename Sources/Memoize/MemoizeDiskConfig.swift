import Foundation

public enum MemoizeDiskConfig {
	nonisolated(unsafe) public static var baseURL: URL = {
        let fallback = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        return fallback
    }()
}


/// Options for Memoize macro usage.
public enum MemoizeLocation {
	case disk(String)

	internal var diskLocation: String {
		switch self {
		case .disk(let string): string
		}
	}
}
