import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {
    
    struct Lrec: ParsableCommand, GrammarCommand {
        
        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        mutating func run() throws {
            let grammar = try Grammar(gen: try loadGrammarFile())
            let eliminatedLeftRecursion = grammar.eliminateLeftRecursion()
            let noLeftRecursionGrammar = Grammar(productions: eliminatedLeftRecursion, start: grammar.start, lexicalTokens: [:])
            
            print("> \(noLeftRecursionGrammar.start)")
            print("")
            print("\(noLeftRecursionGrammar)")
            print("")
            print("# non-terminals: \(noLeftRecursionGrammar.nonTerminals.map{ "\($0)" }.joined(separator: " "))")
            print("# terminals: \(noLeftRecursionGrammar.terminals.map{ "\($0)" }.joined(separator: " "))")
        }
    }
}
