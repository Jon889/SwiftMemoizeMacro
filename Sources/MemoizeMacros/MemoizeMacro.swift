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

		let functionName = funcDecl.name.text
		let cacheName = "__memoizer_\(functionName)"
		let returnTypeClean = returnType.trimmingCharacters(in: .whitespacesAndNewlines)

		var memoizerDecl = "InMemoryMemoizer<\(returnTypeClean)>()"

		if let args = node.arguments?.as(LabeledExprListSyntax.self),
		   let first = args.first,
		   let expr = first.expression.as(FunctionCallExprSyntax.self),
		   expr.calledExpression.description.trimmed == ".disk",
		   let stringLiteral = expr.arguments.first?.expression.as(StringLiteralExprSyntax.self),
		   let fileName = stringLiteral.segments.first?.description
				.replacingOccurrences(of: "\"", with: "")
				.trimmed {

			memoizerDecl = "DiskMemoizer<\(returnTypeClean)>(fileName: \"\(fileName)\")"

			context.diagnose(Diagnostic(
				node: Syntax(funcDecl.name),
				message: MemoizeRequiresCodable(type: returnTypeClean)
			))
		}

		let fullBody = """
		enum __MemoizeStorage {
			static let \(cacheName) = \(memoizerDecl)
		}

		return await __MemoizeStorage.\(cacheName).getOrCreate {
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
