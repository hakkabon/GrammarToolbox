//
//  Fuzzer.swift
//  Grammar-Parser
//
//  Created by Ulf Akerstedt-Inoue on 2024/03/20.
//  Copyright © 2024 hakkabon software. All rights reserved.
//

import Foundation
import ArgumentParser
import Grammar

extension GrammarTool {
    
    struct Fuzz: ParsableCommand {
        static var configuration = CommandConfiguration(abstract: "Create sample parse tree from grammar.")

        @OptionGroup var options: Options
      
        @Argument(help: "Minimum number of non-terminals")
        var min: Int = 2
        
        @Argument(help: "Maximum number of non-terminals")
        var max: Int = 5
        
        mutating func run() throws {
            let inputGrammar: Grammar = switch Notation(argument: options.grammar.pathExtension) {
            case .bnf: try Grammar(bnf: try String(contentsOf: options.grammar), start: options.start)
            case .ebnf: try Grammar(ebnf: try String(contentsOf: options.grammar), start: options.start)
            case .gen: try Grammar(gen: try String(contentsOf: options.grammar))
            case .wsn: try Grammar(wsn: try String(contentsOf: options.grammar), start: options.start)
            case .custom(_):
                //TODO: not implemented yet!
                try Grammar(bnf: try String(contentsOf: options.grammar), start: options.start)
            }

            let (productions, _) = inputGrammar.rewriteToStandardForm()
            let standardGrammar: Grammar = Grammar(productions: productions, start: inputGrammar.start, lexicalTokens: [:])
            
            print("> \(standardGrammar.start)")
            print("\(standardGrammar)")
            print("")
            
            print("# sample sentence generated from grammar")
            let fuzzer = GrammarFuzzer(grammar: standardGrammar, options: GrammarFuzzer.Options(trace: false))
            print(fuzzer.fuzz(start: standardGrammar.start, conditions: GrammarFuzzer.ExpandConditions(minNonTerminals: min, maxNonTerminals: max)))
        }
    }
}
