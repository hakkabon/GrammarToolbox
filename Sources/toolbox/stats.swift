import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {

    struct Stats: ParsableCommand, GrammarCommand {

        static var configuration = CommandConfiguration(
            abstract: "Show grammar statistics: terminal and non-terminal symbol counts."
        )

        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        @Option(name: .customLong("format"), help: "Output format: text (default), json, yaml.")
        var format: OutputFormat = .text

        mutating func run() throws {
            let grammar = try Grammar(gen: try loadGrammarFile())

            let terminals    = grammar.terminals.map    { "\($0)" }.sorted()
            let nonTerminals = grammar.nonTerminals.map { "\($0)" }.sorted()

            switch format {

            case .text:
                print(styleBold("> \(grammar.start)"))
                print("")
                print(colorizeGrammar("\(grammar.bnf)"))
                print("")
                print(styleComment("# terminals (\(terminals.count)): \(terminals.joined(separator: " "))"))
                print(styleComment("# non-terminals (\(nonTerminals.count)): \(nonTerminals.joined(separator: " "))"))

            case .json:
                let output = StatsOutput(
                    start: "\(grammar.start)",
                    terminalCount: terminals.count,
                    terminals: terminals,
                    nonTerminalCount: nonTerminals.count,
                    nonTerminals: nonTerminals
                )
                print(try toJSON(output))

            case .yaml:
                let yaml = YAMLValue.mapping([
                    ("start",             .scalar("\(grammar.start)")),
                    ("terminal_count",    .scalar("\(terminals.count)")),
                    ("terminals",         .sequence(terminals.map { .scalar($0) })),
                    ("non_terminal_count",.scalar("\(nonTerminals.count)")),
                    ("non_terminals",     .sequence(nonTerminals.map { .scalar($0) })),
                ])
                print(toYAML(yaml))
            }
        }

        // MARK: - Codable output model

        private struct StatsOutput: Codable {
            let start: String
            let terminalCount: Int
            let terminals: [String]
            let nonTerminalCount: Int
            let nonTerminals: [String]
        }
    }
}
