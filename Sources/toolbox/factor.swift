import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {
    
    struct Factor: ParsableCommand, GrammarCommand {
        
        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        mutating func run() throws {
            let grammar = try Grammar(gen: try loadGrammarFile())
            let leftFactoredProductions = grammar.leftFactoring()
            let leftFactoredGrammar = Grammar(productions: leftFactoredProductions, start: grammar.start, lexicalTokens: [:])
            
            print("> \(leftFactoredGrammar.start)")
            print("")
            print("\(leftFactoredGrammar)")
            print("")
            print("# non-terminals: \(leftFactoredGrammar.nonTerminals.map{ "\($0)" }.joined(separator: " "))")
            print("# terminals: \(leftFactoredGrammar.terminals.map{ "\($0)" }.joined(separator: " "))")
        }
    }
}
