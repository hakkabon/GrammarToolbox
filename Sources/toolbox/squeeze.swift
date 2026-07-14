import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {

    struct Squeeze: ParsableCommand, GrammarCommand {

        static var configuration = CommandConfiguration(
            abstract: "Hygiene and optimization analysis: undefined symbols, unreachable rules, unit rules, empty rules."
        )

        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        @Option(name: .customLong("format"), help: "Output format: text (default), json, yaml.")
        var format: OutputFormat = .text

        mutating func run() throws {
            let grammar = try Grammar(gen: try loadGrammarFile())

            let terminals    = grammar.terminals.map    { "\($0)" }.sorted()
            let nonTerminals = grammar.nonTerminals.map { "\($0)" }.sorted()

            // --- Analysis ---
            let undefinedNTs = grammar.undefinedNonterminals.map { "\($0)" }.sorted()

            let allProds      = Set(grammar.productions)
            let reachable     = Set(Grammar.eliminateUnusedProductions(productions: grammar.productions, start: grammar.start))
            let unreachable   = allProds.subtracting(reachable).map(\.description).sorted()

            let noUnitRules = Grammar.eliminateUnitRules(productions: grammar.productions)
            let unitRuleProds = allProds.subtracting(noUnitRules).map(\.description).sorted()

            let noEmptyRules = Grammar.eliminateEmpty(productions: grammar.productions, start: grammar.start)
            let emptyRuleProds = allProds.subtracting(noEmptyRules).map(\.description).sorted()

            switch format {

            case .text:
                print(styleBold("> \(grammar.start)"))
                print("")
                print(colorizeGrammar("\(grammar)"))
                print("")
                print(styleComment("# terminals: \(terminals.joined(separator: " "))"))
                print(styleComment("# \(terminals.count) terminals"))
                print(styleComment("# non-terminals: \(nonTerminals.joined(separator: " "))"))
                print(styleComment("# \(nonTerminals.count) non-terminals"))

                if undefinedNTs.isEmpty {
                    print(styleComment("undefined non-terminals: (none)"))
                } else {
                    print(styleWarning("undefined non-terminals: [\(undefinedNTs.joined(separator: ", "))]"))
                }

                if unreachable.isEmpty {
                    print(styleComment("unreachable productions: (none)"))
                } else {
                    print(styleWarning("unreachable productions:"))
                    unreachable.forEach { print("  " + colorizeLine($0)) }
                }

                print(styleComment("unit rules:"))
                if unitRuleProds.isEmpty {
                    print("  (none)")
                } else {
                    unitRuleProds.forEach { print("  " + colorizeLine($0)) }
                }

                print(styleComment("eliminate empty rules:"))
                if emptyRuleProds.isEmpty {
                    print("  (none)")
                } else {
                    emptyRuleProds.forEach { print("  " + colorizeLine($0)) }
                }

            case .json:
                let output = SqueezeOutput(
                    start: "\(grammar.start)",
                    terminalCount: terminals.count,
                    terminals: terminals,
                    nonTerminalCount: nonTerminals.count,
                    nonTerminals: nonTerminals,
                    undefinedNonTerminals: undefinedNTs,
                    unreachableProductions: unreachable,
                    unitRules: unitRuleProds,
                    eliminateEmptyRules: emptyRuleProds
                )
                print(try toJSON(output))

            case .yaml:
                let yaml = YAMLValue.mapping([
                    ("start",                    .scalar("\(grammar.start)")),
                    ("terminal_count",           .scalar("\(terminals.count)")),
                    ("terminals",                .sequence(terminals.map    { .scalar($0) })),
                    ("non_terminal_count",       .scalar("\(nonTerminals.count)")),
                    ("non_terminals",            .sequence(nonTerminals.map { .scalar($0) })),
                    ("undefined_non_terminals",  .sequence(undefinedNTs.map { .scalar($0) })),
                    ("unreachable_productions",  .sequence(unreachable.map  { .scalar($0) })),
                    ("unit_rules",               .sequence(unitRuleProds.map    { .scalar($0) })),
                    ("eliminate_empty_rules",    .sequence(emptyRuleProds.map   { .scalar($0) })),
                ])
                print(toYAML(yaml))
            }
        }

        // MARK: - Codable output model

        private struct SqueezeOutput: Codable {
            let start: String
            let terminalCount: Int
            let terminals: [String]
            let nonTerminalCount: Int
            let nonTerminals: [String]
            let undefinedNonTerminals: [String]
            let unreachableProductions: [String]
            let unitRules: [String]
            let eliminateEmptyRules: [String]
        }
    }
}
