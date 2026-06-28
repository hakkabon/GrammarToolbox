//
//  GrammarToolbox.swift
//  grammar-toolbox
//
//  Created by Ulf Akerstedt-Inoue on 2025/09/27.
//  Copyright © 2024 hakkabon software. All rights reserved.
//

import Foundation
import ArgumentParser
import StandardInput

protocol GrammarCommand: ParsableCommand {
    var grammar: URL? { get }
}

extension GrammarCommand {
    public func loadGrammarFile() throws -> String {
        if let file = grammar, FileManager.default.fileExists(atPath: file.path) {
            return try String(contentsOf: file)
        }
        return stdinput() ?? ""
    }
}

@main
struct GrammarToolbox: ParsableCommand {
    
    static var configuration = CommandConfiguration(
        commandName: "gt",
        abstract: "A collection of BNF grammar manipulation tools.",
        version: "0.0.1",
        subcommands: [
            Bnf.self,
            Copy.self,
            Empty.self,
            Factor.self,
            FF.self,
            Lrec.self,
            Sample.self,
            Squeeze.self,
            Stats.self,
        ],
        defaultSubcommand: Copy.self
    )
}
