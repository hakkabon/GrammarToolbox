import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {
    
    struct Factor: ParsableCommand {
        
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
