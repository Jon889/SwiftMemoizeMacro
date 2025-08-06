import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct MemoizePlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        MemoizeMacro.self
    ]
}
