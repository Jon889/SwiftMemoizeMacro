// The Swift Programming Language
// https://docs.swift.org/swift-book

@attached(body)
public macro Memoize(_ location: MemoizeLocation? = nil) = #externalMacro(
    module: "MemoizeMacros",
    type: "MemoizeMacro"
)

