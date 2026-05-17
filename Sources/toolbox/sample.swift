import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {
    
    struct Sample: ParsableCommand {
        
        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        @Argument(help: "Minimum number of non-terminals")
        var min: Int = 2
        
        @Argument(help: "Maximum number of non-terminals")
        var max: Int = 5
        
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
            print("\(grammar)")
            print("")
            
            print("# sample sentence generated from grammar")
            let fuzzer = GrammarFuzzer(grammar: grammar, options: GrammarFuzzer.Options(trace: false))
            print(fuzzer.fuzz(start: grammar.start, conditions: GrammarFuzzer.ExpandConditions(minNonTerminals: min, maxNonTerminals: max)))
        }
    }
}
