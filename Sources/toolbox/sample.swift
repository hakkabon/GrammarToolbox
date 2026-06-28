import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {
    
    struct Sample: ParsableCommand, GrammarCommand {
        
        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        @Argument(help: "Minimum number of non-terminals")
        var min: Int = 2
        
        @Argument(help: "Maximum number of non-terminals")
        var max: Int = 5
        
        mutating func run() throws {
            let grammar = try Grammar(gen: try loadGrammarFile())
            print("> \(grammar.start)")
            print("\(grammar)")
            print("")
            
            print("# sample sentence generated from grammar")
            let fuzzer = GrammarFuzzer(grammar: grammar, options: GrammarFuzzer.Options(trace: false))
            print(fuzzer.fuzz(start: grammar.start, conditions: GrammarFuzzer.ExpandConditions(minNonTerminals: min, maxNonTerminals: max)))
        }
    }
}
