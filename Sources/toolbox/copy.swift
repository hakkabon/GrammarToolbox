import Foundation
import ArgumentParser
import Grammar
import StandardInput

extension GrammarToolbox {

    struct Copy: ParsableCommand, GrammarCommand {

        static var configuration = CommandConfiguration(
            abstract: "Parse and pretty-print the grammar along with its terminal symbols."
        )

        @Argument(help: "Grammar file name.", transform: URL.init(fileURLWithPath:))
        var grammar: URL?

        mutating func run() throws {
            let grammar = try Grammar(gen: try loadGrammarFile())

            print(styleBold("> \(grammar.start)"))
            print("")
            print(colorizeGrammar("\(grammar)"))
            print("")
            print(styleComment("# terminals: \(grammar.terminals.map { "\($0)" }.joined(separator: " "))"))
        }
    }
}
