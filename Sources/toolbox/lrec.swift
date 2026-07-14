import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {

    struct Lrec: ParsableCommand, GrammarCommand {

        static var configuration = CommandConfiguration(
            abstract: "Eliminate direct left recursion, converting rules to right-recursive form."
        )

        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        mutating func run() throws {
            let grammar = try Grammar(gen: try loadGrammarFile())
            let eliminatedLeftRecursion = grammar.eliminateLeftRecursion()
            let noLRecGrammar = Grammar(productions: eliminatedLeftRecursion, start: grammar.start, lexicalTokens: [:])

            print(styleBold("> \(noLRecGrammar.start)"))
            print("")
            print(colorizeGrammar("\(noLRecGrammar)"))
            print("")
            print(styleComment("# non-terminals: \(noLRecGrammar.nonTerminals.map { "\($0)" }.joined(separator: " "))"))
            print(styleComment("# terminals: \(noLRecGrammar.terminals.map { "\($0)" }.joined(separator: " "))"))
        }
    }
}
