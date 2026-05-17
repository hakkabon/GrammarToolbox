import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {
    
    struct Stats: ParsableCommand {
        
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
            print("\(grammar.bnf)")
            print("")
            let tc = grammar.terminals.count
            let ntc = grammar.nonTerminals.count
            print("# terminals (\(tc)): \(grammar.terminals.map{ "\($0)" }.joined(separator: " "))")
            print("# non-terminals (\(ntc)): \(grammar.nonTerminals.map{ "\($0)" }.joined(separator: " "))")
        }
    }
}
