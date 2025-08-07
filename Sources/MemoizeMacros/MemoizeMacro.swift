import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftDiagnostics
import Foundation

public struct MemoizeMacro: BodyMacro {
	public static func expansion(
		of node: AttributeSyntax,
		providingBodyFor declaration: some DeclSyntaxProtocol & WithOptionalCodeBlockSyntax,
		in context: some MacroExpansionContext
	) throws -> [CodeBlockItemSyntax] {
		guard let funcDecl = declaration.as(FunctionDeclSyntax.self),
			  funcDecl.signature.parameterClause.parameters.isEmpty,
			  let returnType = funcDecl.signature.returnClause?.type.description.trimmed,
			  funcDecl.signature.effectSpecifiers?.asyncSpecifier != nil,
			  let originalBody = funcDecl.body else {
			throw CustomError("Only async functions with no arguments are supported")
		}

		let returnTypeClean = returnType.trimmingCharacters(in: .whitespacesAndNewlines)

		let locationArgument = node.arguments?.as(LabeledExprListSyntax.self)?.first?.expression.as(FunctionCallExprSyntax.self)

		let memoizerDecl = if let locationArgument {
			"DiskMemoizer<\(returnTypeClean)>(location: \(locationArgument))"
		} else {
			"InMemoryMemoizer<\(returnTypeClean)>()"
		}

		let memoizeStorageName = context.makeUniqueName("Storage")
		let cacheName = "memoizer"
		let isThrowsFunctions = funcDecl.signature.effectSpecifiers?.throwsClause?.throwsSpecifier != nil
		let tryOrEmpty = isThrowsFunctions ? "try " : ""
		let fullBody = """
		enum \(memoizeStorageName) {
			static let \(cacheName) = \(memoizerDecl)
		}

		return \(tryOrEmpty)await \(memoizeStorageName).\(cacheName).getOrCreate {
			\(originalBody.statements)
		}
		"""

		return CodeBlockItemListSyntax(stringLiteral: fullBody).map { $0 }
	}
}

// MARK: - Errors

struct CustomError: Error, CustomStringConvertible {
	let description: String
	init(_ message: String) { self.description = message }
}

struct MemoizeRequiresCodable: DiagnosticMessage {
	let type: String

	var message: String {
		"Return type `\(type)` must conform to Codable when using @Memoize(.disk(...))"
	}

	var diagnosticID: MessageID {
		.init(domain: "MemoizeMacro", id: "DiskMemoizerRequiresCodable")
	}

	var severity: DiagnosticSeverity { .error }
}

// MARK: - Utilities

extension String {
	var trimmed: String {
		trimmingCharacters(in: .whitespacesAndNewlines)
	}
}
