import MacroTesting
import Testing
import MemoizeMacros

@Suite(.macros([MemoizeMacro.self], record: .missing))
struct MemoizeTests {
	@Test
	func testDiskMacroExpansion() async throws {
		assertMacro {
			"""
			@Memoize(.disk("stations"))
			func getStations() async -> [String] { [] }
			"""
		} expansion: {
			"""
			func getStations() async -> [String] {
			    enum __macro_local_7StoragefMu_ {
			    	static let memoizer = {
			    		let fileName: MemoizeLocation = .disk("stations")
			    		return DiskMemoizer<[String]>(fileName: fileName.diskLocation)
			    	}()
			    }
			    return await __macro_local_7StoragefMu_.memoizer.getOrCreate {
			    	[]
			    }
			}
			"""
		}
    }

	@Test
	func testDiskNonCodableMacroExpansion() async throws {
		struct Bar {}
		assertMacro {
		   """
		   @Memoize(.disk("stations"))
		   func getStations() async -> Bar { Bar() }
		   """
		} expansion: {
			"""
			func getStations() async -> Bar {
			    enum __macro_local_7StoragefMu_ {
			    	static let memoizer = {
			    		let fileName: MemoizeLocation = .disk("stations")
			    		return DiskMemoizer<Bar>(fileName: fileName.diskLocation)
			    	}()
			    }
			    return await __macro_local_7StoragefMu_.memoizer.getOrCreate {
			    	Bar()
			    }
			}
			"""
		}
	}

	@Test
	func testMemoryMacroExpansion() async throws {
		assertMacro {
			"""
			@Memoize
			func getStations() async -> [String] { [] }
			"""
		} expansion: {
			"""
			func getStations() async -> [String] {
			    enum __macro_local_7StoragefMu_ {
			    	static let memoizer = InMemoryMemoizer<[String]>()
			    }
			    return await __macro_local_7StoragefMu_.memoizer.getOrCreate {
			    	[]
			    }
			}
			"""
		}
	}

	@Test
	func testMacroAsyncOnly() async throws {
		assertMacro {
		   """
		   @Memoize
		   func getStations() -> [String] { [] }
		   """
		} diagnostics: {
			"""
			@Memoize
			┬───────
			╰─ 🛑 Only async functions with no arguments are supported
			func getStations() -> [String] { [] }
			"""
		}
	}

	@Test
	func testMacroNoArguments() async throws {
		assertMacro {
		   """
		   @Memoize
		   func getStations(foo: String) async -> [String] { [] }
		   """
		} diagnostics: {
			"""
			@Memoize
			┬───────
			╰─ 🛑 Only async functions with no arguments are supported
			func getStations(foo: String) async -> [String] { [] }
			"""
		}
	}

	@Test
	func testMacroNoThrows() async throws {
		assertMacro {
		   """
		   @Memoize
		   func getStations() async throws -> [String] { [] }
		   """
		} expansion: {
			"""
			func getStations() async throws -> [String] {
			    enum __macro_local_7StoragefMu_ {
			    	static let memoizer = InMemoryMemoizer<[String]>()
			    }
			    return try await __macro_local_7StoragefMu_.memoizer.getOrCreate {
			    	[]
			    }
			}
			"""
		}
	}
}
