//
//  MemoizeTests.swift
//  Memoize
//
//  Created by Jonathan Bailey on 07/08/2025.
//

import Testing
import Memoize

struct MemoizeTests {

    @Test func create_block_is_only_called_once() async throws {
        let memoizer = Memoizer<String>()
		await confirmation { calledCreate in
			#expect(await memoizer.getOrCreate {
				calledCreate()
				return "hello"
			} == "hello")
			#expect(await memoizer.getOrCreate {
				calledCreate()
				return "world"
			} == "hello")
		}
    }

}
