import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {
    
    struct Squeeze: ParsableCommand {
        
        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        mutating func run() throws {

            let input: String =
            if let grammarfile = grammar, FileManager.default.fileExists(atPath: grammarfile.path) {
                try String(contentsOf: grammarfile)
            } else {
                // Automatically falls back to standard input
                stdinput() ?? ""
            }

            let grammar = try Grammar(gen: input)
            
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
            
            let unused = Grammar.eliminateUnusedProductions(productions: grammar.productions, start: grammar.start)
            print("unused productions: \(unused.reduce("", { $0 + $1.description + "\n" })) ")
            
            let unitRules = Grammar.eliminateUnitRules(productions: grammar.productions)
            print("unit rules: \(unitRules.reduce("", { $0 + $1.description + "\n" })) ")
            
            let eliminateEmpty = Grammar.eliminateEmpty(productions: grammar.productions, start: grammar.start)
            print("eliminate empty rules: \(eliminateEmpty.reduce("", { $0 + $1.description + "\n" })) ")
        }
    }
}
