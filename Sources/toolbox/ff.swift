import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {

    struct FF: ParsableCommand, GrammarCommand {

        static var configuration = CommandConfiguration(
            abstract: "Compute FIRST and FOLLOW sets and check LL(1) membership."
        )

        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        @Option(name: .customLong("format"), help: "Output format: text (default), json, yaml.")
        var format: OutputFormat = .text

        mutating func run() throws {
            let grammar = try Grammar(gen: try loadGrammarFile())

            let terminals    = grammar.terminals.map    { "\($0)" }.sorted()
            let nonTerminals = grammar.nonTerminals.map { "\($0)" }.sorted()
            let generated    = grammar.generatedNonTerminals.map { "\($0)" }.sorted()

            let (first, follow) = grammar.firstAndFollow()
            let isLL1 = grammar.isLL1(first: first, follow: follow)

            // Build sorted, stringified first/follow dictionaries
            let firstSets: [(String, [String])] = first
                .sorted { $0.key.description < $1.key.description }
                .map { (k, v) in ("\(k)", v.sorted { $0.description < $1.description }.map { $0.description }) }

            let followSets: [(String, [String])] = follow
                .sorted { $0.key.description < $1.key.description }
                .map { (k, v) in ("\(k)", v.sorted { $0.description < $1.description }.map { $0.description }) }

            switch format {

            case .text:
                print(styleBold("> \(grammar.start)"))
                print("")
                print(colorizeGrammar("\(grammar)"))
                print("")
                print(styleComment("# terminals: \(terminals.joined(separator: ", "))"))
                print(styleComment("# generated non-terminals: \(generated.joined(separator: " "))"))
                print(styleComment("# non-terminals: \(nonTerminals.joined(separator: ", "))"))

                for (sym, set) in firstSets {
                    let label  = "first(\(sym))"
                    let setStr = "{ \(set.joined(separator: ", ")) }"
                    print(styleSetLine(label: label, set: setStr))
                }
                for (sym, set) in followSets {
                    let label  = "follow(\(sym))"
                    let setStr = "{ \(set.joined(separator: ", ")) }"
                    print(styleSetLine(label: label, set: setStr))
                }
                let verdict = "Grammar is LL(1): \(isLL1 ? "Yes" : "No")"
                print(isLL1 ? styleCyan(verdict) : styleWarning(verdict))

            case .json:
                let output = FFOutput(
                    start: "\(grammar.start)",
                    terminals: terminals,
                    generatedNonTerminals: generated,
                    nonTerminals: nonTerminals,
                    first: Dictionary(uniqueKeysWithValues: firstSets),
                    follow: Dictionary(uniqueKeysWithValues: followSets),
                    isLL1: isLL1
                )
                print(try toJSON(output))

            case .yaml:
                let firstMapping = YAMLValue.mapping(
                    firstSets.map { (k, v) in (k, YAMLValue.sequence(v.map { .scalar($0) })) }
                )
                let followMapping = YAMLValue.mapping(
                    followSets.map { (k, v) in (k, YAMLValue.sequence(v.map { .scalar($0) })) }
                )
                let yaml = YAMLValue.mapping([
                    ("start",                   .scalar("\(grammar.start)")),
                    ("terminals",               .sequence(terminals.map  { .scalar($0) })),
                    ("generated_non_terminals", .sequence(generated.map  { .scalar($0) })),
                    ("non_terminals",           .sequence(nonTerminals.map { .scalar($0) })),
                    ("first",                   firstMapping),
                    ("follow",                  followMapping),
                    ("is_ll1",                  .scalar(isLL1 ? "true" : "false")),
                ])
                print(toYAML(yaml))
            }
        }

        // MARK: - Codable output model

        private struct FFOutput: Codable {
            let start: String
            let terminals: [String]
            let generatedNonTerminals: [String]
            let nonTerminals: [String]
            let first: [String: [String]]
            let follow: [String: [String]]
            let isLL1: Bool
        }
    }
}

// MARK: - Helpers

private func styleSetLine(label: String, set: String) -> String {
    // Colorize the non-terminal inside first(...) / follow(...)
    // e.g. "first(E)" or "follow(Ex)"
    let coloredLabel = styleCyan(label)
    let coloredSet   = colorizeLine(set)
    return "\(coloredLabel): \(coloredSet)"
}
