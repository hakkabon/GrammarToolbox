import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {
    
    struct Lrec: ParsableCommand {
        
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
