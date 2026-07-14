//
//  OutputFormat.swift
//  grammar-toolbox
//
//  Shared output format option used by stats, ff, and squeeze commands.
//

import Foundation
import ArgumentParser

// MARK: - Output format enum

enum OutputFormat: String, ExpressibleByArgument, CaseIterable {
    case text
    case json
    case yaml

    init?(argument: String) {
        self.init(rawValue: argument.lowercased())
    }
}

// MARK: - JSON helpers

/// Encodes a `Codable` value to a pretty-printed JSON string.
func toJSON<T: Encodable>(_ value: T) throws -> String {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    let data = try encoder.encode(value)
    return String(decoding: data, as: UTF8.self)
}

// MARK: - Minimal YAML serializer
//
// Foundation has no built-in YAML encoder.  Rather than adding a dependency,
// we hand-roll a serializer sufficient for the flat data shapes used by this
// tool (string scalars, string arrays, and string→[string] dictionaries).

func toYAML(_ value: YAMLValue, indent: Int = 0) -> String {
    let pad = String(repeating: "  ", count: indent)
    switch value {
    case .scalar(let s):
        return yamlQuote(s)
    case .sequence(let items):
        if items.isEmpty { return "[]" }
        return items.map { "\(pad)- \(toYAML($0, indent: indent + 1))" }.joined(separator: "\n")
    case .mapping(let pairs):
        return pairs.map { (k, v) in
            switch v {
            case .scalar:
                return "\(pad)\(k): \(toYAML(v, indent: indent))"
            case .sequence(let items) where items.isEmpty:
                return "\(pad)\(k): []"
            case .sequence:
                return "\(pad)\(k):\n\(toYAML(v, indent: indent + 1))"
            case .mapping:
                return "\(pad)\(k):\n\(toYAML(v, indent: indent + 1))"
            }
        }.joined(separator: "\n")
    }
}

enum YAMLValue {
    case scalar(String)
    case sequence([YAMLValue])
    case mapping([(String, YAMLValue)])
}

// Quote a YAML scalar only when needed (contains special chars or is empty).
private func yamlQuote(_ s: String) -> String {
    let needsQuoting = s.isEmpty
        || s.contains(":")
        || s.contains("#")
        || s.contains("\"")
        || s.hasPrefix(" ")
        || s.hasSuffix(" ")
        || ["true","false","null","yes","no"].contains(s.lowercased())
    return needsQuoting ? "\"\(s.replacingOccurrences(of: "\"", with: "\\\""))\"" : s
}
