//
//  ANSIColor.swift
//  grammar-toolbox
//
//  Grammar-aware color helpers built on top of the TerminalColors package.
//  TTY detection and NO_COLOR support are fully delegated to ANSIStyle.isColorEnabled.
//

import Foundation
import TerminalColors

// MARK: - Colour palette

private let colorNonTerminal = TerminalColor(fg: .blue,   .bold)      // bold blue  — non-terminals
private let colorTerminal    = TerminalColor(fg: .green)               // green      — terminals
private let colorBold        = TerminalColor(fg: .white,  .bold)      // bold white — section headers
private let colorComment     = TerminalColor(fg: nil, bg: nil, .dim)  // dim        — "# ..." lines
private let colorWarning     = TerminalColor(fg: .yellow)              // yellow     — warnings
private let colorError       = TerminalColor(fg: .red,    .bold)      // bold red   — errors
private let colorCyan        = TerminalColor(fg: .cyan1)               // cyan       — set labels (ff)

// MARK: - Named style functions

func styleNonTerminal(_ s: String) -> String { "\(s, color: colorNonTerminal)" }
func styleTerminal(_ s: String)    -> String { "\(s, color: colorTerminal)" }
func styleBold(_ s: String)        -> String { "\(s, color: colorBold)" }
func styleComment(_ s: String)     -> String { "\(s, color: colorComment)" }
func styleWarning(_ s: String)     -> String { "\(s, color: colorWarning)" }
func styleError(_ s: String)       -> String { "\(s, color: colorError)" }
func styleCyan(_ s: String)        -> String { "\(s, color: colorCyan)" }

// MARK: - Grammar-aware line colorizer

/// Colorizes a single line of grammar text, finding `<…>` non-terminal spans,
/// `"…"` terminal spans, and bare `ε`, and applying the appropriate style to each.
func colorizeLine(_ line: String) -> String {
    guard ANSIStyle.isColorEnabled else { return line }

    var result = ""
    var i = line.startIndex

    while i < line.endIndex {
        let ch = line[i]
        let next = line.index(after: i)

        if ch == "<" {
            // Non-terminal: scan for closing ">"
            if let end = line[i...].firstIndex(of: ">") {
                result += styleNonTerminal(String(line[i...end]))
                i = line.index(after: end)
                continue
            }
        }

        if ch == "\"" {
            // Terminal literal: scan for closing quote
            if next < line.endIndex, let end = line[next...].firstIndex(of: "\"") {
                result += styleTerminal(String(line[i...end]))
                i = line.index(after: end)
                continue
            }
        }

        if ch == "ε" {
            result += styleTerminal("ε")
            i = next
            continue
        }

        result.append(ch)
        i = next
    }

    return result
}

/// Colorizes a full grammar dump (multi-line string as produced by `"\(grammar)"`).
func colorizeGrammar(_ text: String) -> String {
    guard ANSIStyle.isColorEnabled else { return text }
    return text.split(separator: "\n", omittingEmptySubsequences: false)
        .map { colorizeLine(String($0)) }
        .joined(separator: "\n")
}

/// Colorizes a derivation tree string (multi-line output from `GrammarFuzzer.fuzz()`).
/// Tree lines look like: `E`, `┗╸T`, `  ┣╸"id"`, `    ┗╸ε`.
func colorizeTree(_ text: String) -> String {
    guard ANSIStyle.isColorEnabled else { return text }

    let treeChars: Set<Character> = ["┣", "╸", "┗", "┃", " "]

    return text.split(separator: "\n", omittingEmptySubsequences: false)
        .map { rawLine -> String in
            let line = String(rawLine)
            let prefixEnd = line.firstIndex(where: { !treeChars.contains($0) }) ?? line.endIndex
            let prefix  = String(line[..<prefixEnd])
            let content = String(line[prefixEnd...]).trimmingCharacters(in: .whitespaces)

            if content.hasPrefix("<") && content.hasSuffix(">") {
                return prefix + styleNonTerminal(content)
            }
            if (content.hasPrefix("\"") && content.hasSuffix("\"")) || content == "ε" {
                return prefix + styleTerminal(content)
            }
            // Bare non-terminal names at tree root level
            if !content.isEmpty {
                return prefix + styleNonTerminal(content)
            }
            return line
        }
        .joined(separator: "\n")
}
