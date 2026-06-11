//
//  GrammarToolbox.swift
//  grammar-toolbox
//
//  Created by Ulf Akerstedt-Inoue on 2025/09/27.
//  Copyright © 2024 hakkabon software. All rights reserved.
//

import Foundation
import ArgumentParser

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
