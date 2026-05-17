import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {
    
    struct Empty: ParsableCommand {
        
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
            let eliminateEmpty = Grammar.eliminateEmpty(productions: grammar.productions, start: grammar.start)
            let eliminateEmptyGrammar = Grammar(productions: eliminateEmpty, start: grammar.start, lexicalTokens: [:])
            print("> \(eliminateEmptyGrammar.start)")
            print("\(eliminateEmptyGrammar)")
            print("")
            let tc = eliminateEmptyGrammar.terminals.count
            let ntc = eliminateEmptyGrammar.nonTerminals.count
            print("# terminals (\(tc)): \(eliminateEmptyGrammar.terminals.map{ "\($0)" }.joined(separator: " "))")
            print("# non-terminals (\(ntc)): \(eliminateEmptyGrammar.nonTerminals.map{ "\($0)" }.joined(separator: " "))")
        }
    }
}
