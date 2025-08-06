// The Swift Programming Language
// https://docs.swift.org/swift-book

@attached(body)
public macro Memoize(_ location: MemoizeLocation = .memory) = #externalMacro(
    module: "MemoizeMacros",
    type: "MemoizeMacro"
)

