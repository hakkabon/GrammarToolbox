import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {

    struct Empty: ParsableCommand, GrammarCommand {

        static var configuration = CommandConfiguration(
            abstract: "Eliminate epsilon (empty) productions from the grammar."
        )

        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        mutating func run() throws {
            let grammar = try Grammar(gen: try loadGrammarFile())
            let eliminateEmpty = Grammar.eliminateEmpty(productions: grammar.productions, start: grammar.start)
            let eliminateEmptyGrammar = Grammar(productions: eliminateEmpty, start: grammar.start, lexicalTokens: [:])

            let tc  = eliminateEmptyGrammar.terminals.count
            let ntc = eliminateEmptyGrammar.nonTerminals.count

            print(styleBold("> \(eliminateEmptyGrammar.start)"))
            print(colorizeGrammar("\(eliminateEmptyGrammar)"))
            print("")
            print(styleComment("# terminals (\(tc)): \(eliminateEmptyGrammar.terminals.map { "\($0)" }.joined(separator: " "))"))
            print(styleComment("# non-terminals (\(ntc)): \(eliminateEmptyGrammar.nonTerminals.map { "\($0)" }.joined(separator: " "))"))
        }
    }
}
