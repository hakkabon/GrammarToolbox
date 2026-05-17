import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {
    
    struct FF: ParsableCommand {
        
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
            print("# terminals: \(grammar.terminals.map{ "\($0)" }.joined(separator: ", "))")
            print("# generated non-terminals: \(grammar.generatedNonTerminals.map{ "\($0)" }.joined(separator: " "))")
            print("# non-terminals: \(grammar.nonTerminals.map{ "\($0)" }.joined(separator: ", "))")
            
            let (first,follow) = grammar.firstAndFollow()
            for (symbol, firstSet) in first.sorted(by: { $0.key.description < $1.key.description }) {
                let sortedSet = firstSet.sorted(by: { $0.description < $1.description })
                print("first(\(symbol)): { \(sortedSet.map { $0.description }.joined(separator: ", ")) }")
            }
            for (symbol, followSet) in follow.sorted(by: { $0.key.description < $1.key.description }) {
                let sortedSet = followSet.sorted(by: { $0.description < $1.description })
                print("follow(\(symbol)): { \(sortedSet.map { $0.description }.joined(separator: ", ")) }")
            }
            print("Grammar id ll(1): \(grammar.isLL1(first: first, follow: follow) ? "Yes" : "No")")
        }
    }
}
