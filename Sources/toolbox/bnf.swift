import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {

    struct Bnf: ParsableCommand, GrammarCommand {

        static var configuration = CommandConfiguration(
            abstract: "Rewrite grammar to standard BNF form, expanding any extended notation."
        )

        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        mutating func run() throws {
            let grammar = try Grammar(gen: try loadGrammarFile())

            print(styleBold("> \(grammar.start)"))
            print("")
            print(colorizeGrammar("\(grammar)"))
            print("")
            print(styleComment("# terminals: \(grammar.terminals.map { "\($0)" }.joined(separator: " "))"))
            print(styleComment("# non-terminals: \(grammar.nonTerminals.map { "\($0)" }.joined(separator: " "))"))
            print(styleComment("# generated non-terminals: \(grammar.generatedNonTerminals.map { "\($0)" }.joined(separator: " "))"))
        }
    }
}
