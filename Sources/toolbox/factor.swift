import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {

    struct Factor: ParsableCommand, GrammarCommand {

        static var configuration = CommandConfiguration(
            abstract: "Apply left-factoring to resolve common prefixes in alternative productions."
        )

        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        mutating func run() throws {
            let grammar = try Grammar(gen: try loadGrammarFile())
            let leftFactoredProductions = grammar.leftFactoring()
            let leftFactoredGrammar = Grammar(productions: leftFactoredProductions, start: grammar.start, lexicalTokens: [:])

            print(styleBold("> \(leftFactoredGrammar.start)"))
            print("")
            print(colorizeGrammar("\(leftFactoredGrammar)"))
            print("")
            print(styleComment("# non-terminals: \(leftFactoredGrammar.nonTerminals.map { "\($0)" }.joined(separator: " "))"))
            print(styleComment("# terminals: \(leftFactoredGrammar.terminals.map { "\($0)" }.joined(separator: " "))"))
        }
    }
}
