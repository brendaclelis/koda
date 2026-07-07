//
//  KodaLogger.swift
//  leanring-buddy
//
//  Structured local logging for diagnostics. Do not pass transcripts,
//  screen text, API keys, email addresses, or other PII in metadata.
//

import Foundation
import os

nonisolated enum KodaLogger {
    private static let logger = Logger(subsystem: "com.brendaclelis.koda", category: "app")

    static func info(_ event: String, metadata: [String: String] = [:]) {
        logger.info("\(formatted(event: event, metadata: metadata), privacy: .public)")
    }

    static func warning(_ event: String, metadata: [String: String] = [:]) {
        logger.warning("\(formatted(event: event, metadata: metadata), privacy: .public)")
    }

    static func error(_ event: String, metadata: [String: String] = [:]) {
        logger.error("\(formatted(event: event, metadata: metadata), privacy: .public)")
    }

    private static func formatted(event: String, metadata: [String: String]) -> String {
        let metadataText = metadata
            .sorted { $0.key < $1.key }
            .map { key, value in "\(key)=\(sanitize(value))" }
            .joined(separator: " ")

        guard !metadataText.isEmpty else { return "event=\(sanitize(event))" }
        return "event=\(sanitize(event)) \(metadataText)"
    }

    private static func sanitize(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\r", with: " ")
            .replacingOccurrences(of: "\"", with: "'")
    }
}
