import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {

    struct Sample: ParsableCommand, GrammarCommand {

        static var configuration = CommandConfiguration(
            abstract: "Generate random sample sentences from a grammar."
        )

        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        @Option(name: .customLong("min"), help: "Minimum number of non-terminal expansions. (default: 2)")
        var min: Int = 2

        @Option(name: .customLong("max"), help: "Maximum number of non-terminal expansions. (default: 5)")
        var max: Int = 5

        @Option(name: .customLong("count"), help: "Number of sentences to generate. (default: 1)")
        var count: Int = 1

        @Flag(name: .customLong("plain"), help: "Output only the final sentence string — no grammar header or tree structure. Useful for piping.")
        var plain: Bool = false

        @Flag(name: .customLong("trace"), help: "Show the derivation trace during expansion.")
        var trace: Bool = false

        mutating func run() throws {
            let grammar = try Grammar(gen: try loadGrammarFile())

            // Print grammar header unless --plain is active
            if !plain {
                print(styleBold("> \(grammar.start)"))
                print(colorizeGrammar("\(grammar)"))
                print("")
                print(styleComment("# sample sentence\(count == 1 ? "" : "s") generated from grammar"))
            }

            let fuzzer = GrammarFuzzer(
                grammar: grammar,
                options: GrammarFuzzer.Options(trace: trace)
            )
            let conditions = GrammarFuzzer.ExpandConditions(
                minNonTerminals: min,
                maxNonTerminals: max
            )

            for _ in 0..<count {
                let treeOutput = fuzzer.fuzz(start: grammar.start, conditions: conditions)

                if plain {
                    // Extract only the terminal leaf tokens from the tree output.
                    // Each line in treeOutput is either a non-terminal node label or a terminal leaf.
                    // Terminals are always: "..." quoted strings, or ε — they never start with a letter
                    // that is not preceded by quote/epsilon. We collect leaves and join them.
                    let sentence = extractSentence(from: treeOutput)
                    print(sentence)
                } else {
                    print(colorizeTree(treeOutput))
                    if count > 1 { print("") }
                }
            }
        }
    }
}

// MARK: - Helpers

/// Extracts the flat terminal string from a `GrammarFuzzer` tree output.
///
/// The tree is a multi-line string where:
/// - Non-terminal lines look like: `E`, `┗╸T`, `  ┣╸Ex`
/// - Terminal leaf lines look like: `┗╸"id"`, `  ┗╸"+"`, `    ┗╸ε`
///
/// Terminals always render as a quoted string (`"..."`) or the epsilon symbol (`ε`).
/// We collect those tokens in order and join them with spaces.
private func extractSentence(from treeOutput: String) -> String {
    let treeChars: Set<Character> = ["┣", "╸", "┗", "┃", " "]
    var tokens: [String] = []

    for line in treeOutput.split(separator: "\n", omittingEmptySubsequences: false) {
        let content = String(line).drop(while: { treeChars.contains($0) })
        let trimmed = content.trimmingCharacters(in: .whitespaces)

        // Terminals: quoted literals ("...") or epsilon
        if (trimmed.hasPrefix("\"") && trimmed.hasSuffix("\"")) ||
            trimmed == "ε" || trimmed == "epsilon" {
            // Strip surrounding quotes from the token for plain text output
            if trimmed.hasPrefix("\"") && trimmed.hasSuffix("\"") && trimmed.count >= 2 {
                tokens.append(String(trimmed.dropFirst().dropLast()))
            } else {
                tokens.append(trimmed)
            }
        }
    }

    return tokens.joined(separator: " ")
}
