import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {
    
    struct Squeeze: ParsableCommand, GrammarCommand {
        
        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        mutating func run() throws {
            let grammar = try Grammar(gen: try loadGrammarFile())
            
            print("> \(grammar.start)")
            print("")
            print("\(grammar)")
            print("")
            print("# terminals: \(grammar.terminals.map{ "\($0)" }.joined(separator: " "))")
            print("# \(grammar.terminals.count) terminals")
            print("# non-terminals: \(grammar.nonTerminals.map{ "\($0)" }.joined(separator: " "))")
            print("# \(grammar.nonTerminals.count) non-terminals")
            
            let undefined = grammar.undefinedNonterminals
            print("undefined non-terminals: \(undefined)")
            
            // Highlight actual unreachable/unused rules:
            let allProds = Set(grammar.productions)
            let reachable = Set(Grammar.eliminateUnusedProductions(productions: grammar.productions, start: grammar.start))
            let unused = allProds.subtracting(reachable)
            print("unreachable productions: \(unused.map(\.description).joined(separator: "\n"))")
            
            let unitRules = Grammar.eliminateUnitRules(productions: grammar.productions)
            print("unit rules: \(unitRules.reduce("", { $0 + $1.description + "\n" })) ")
            
            let eliminateEmpty = Grammar.eliminateEmpty(productions: grammar.productions, start: grammar.start)
            print("eliminate empty rules: \(eliminateEmpty.reduce("", { $0 + $1.description + "\n" })) ")
        }
    }
}
