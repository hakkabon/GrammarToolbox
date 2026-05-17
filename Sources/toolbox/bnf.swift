import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {
    
    struct Bnf: ParsableCommand {
        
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
            print("# non-terminals: \(grammar.nonTerminals.map{ "\($0)" }.joined(separator: " "))")
            print("# generated non-terminals: \(grammar.generatedNonTerminals.map{ "\($0)" }.joined(separator: " "))")
        }
    }
}
