import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {
    
    struct Bnf: ParsableCommand, GrammarCommand {
        
        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        mutating func run() throws {
            let grammar = try Grammar(gen: try loadGrammarFile())

            print("> \(grammar.start)")
            print("")
            print("\(grammar)")
            print("")
            print("# terminals: \(grammar.terminals.map{ "\($0)" }.joined(separator: " "))")
            print("# non-terminals: \(grammar.nonTerminals.map{ "\($0)" }.joined(separator: " "))")
            print("# generated non-terminals: \(grammar.generatedNonTerminals.map{ "\($0)" }.joined(separator: " "))")
        }
    }
}
