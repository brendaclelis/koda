//
//  AppBundleConfiguration+Parsing.swift
//  leanring-buddy
//
//  Parsing helpers for runtime configuration and external secrets files.
//

import Foundation

extension AppBundleConfiguration {
    static func stringValue(forKey key: String, environmentKeys: [String] = []) -> String? {
        if let bundledInfoValue = normalizedConfigurationValue(Bundle.main.object(forInfoDictionaryKey: key) as? String) {
            return bundledInfoValue
        }

        if let resourceInfoPath = Bundle.main.path(forResource: "Info", ofType: "plist"),
           let resourceInfo = NSDictionary(contentsOfFile: resourceInfoPath),
           let resourceInfoValue = normalizedConfigurationValue(resourceInfo[key] as? String) {
            return resourceInfoValue
        }

        return stringValueFromEnvironment(forKey: key, environmentKeys: environmentKeys)
    }

    static func userDefaultsValue(forKey key: String) -> String? {
        normalizedConfigurationValue(UserDefaults.standard.string(forKey: key))
    }

    static func stringValueFromEnvironment(forKey key: String, environmentKeys: [String]) -> String? {
        for environmentKey in [key] + environmentKeys {
            if let environmentValue = normalizedConfigurationValue(ProcessInfo.processInfo.environment[environmentKey]) {
                return environmentValue
            }
        }

        return nil
    }

    static func localDevelopmentEnvironmentValue(forKey key: String) -> String? {
        for environmentFileURL in localDevelopmentEnvironmentFileURLs() {
            guard let fileContents = try? String(contentsOf: environmentFileURL, encoding: .utf8),
                  let value = environmentValue(forKey: key, in: fileContents) else {
                continue
            }

            return value
        }

        return nil
    }

    static func numberValue(forKey key: String, defaultValue: Double, minimumValue: Double) -> Double {
        let rawValue = stringValueFromEnvironment(forKey: key, environmentKeys: [])
            ?? localDevelopmentEnvironmentValue(forKey: key)

        guard let rawValue,
              let parsedValue = Double(rawValue),
              parsedValue >= minimumValue else {
            return defaultValue
        }

        return parsedValue
    }

    static func boolValue(forKey key: String, defaultValue: Bool) -> Bool {
        let rawValue = stringValueFromEnvironment(forKey: key, environmentKeys: [])
            ?? localDevelopmentEnvironmentValue(forKey: key)

        guard let rawValue else { return defaultValue }
        switch rawValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "1", "true", "yes", "on":
            return true
        case "0", "false", "no", "off":
            return false
        default:
            return defaultValue
        }
    }

    static func providerBaseURL(infoKey: String, environmentKey: String) -> URL? {
        let rawValue = stringValue(forKey: infoKey, environmentKeys: [environmentKey])
            ?? localDevelopmentEnvironmentValue(forKey: environmentKey)
        guard let rawValue else { return nil }
        return URL(string: rawValue.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    static func localDevelopmentEnvironmentFileURLs() -> [URL] {
        let fileManager = FileManager.default
        var urls: [URL] = []
        let environment = ProcessInfo.processInfo.environment

        if let explicitSecretsFilePath = normalizedConfigurationValue(environment[explicitSecretsFileEnvironmentKey]) {
            urls.append(URL(fileURLWithPath: explicitSecretsFilePath))
        }

        let homeDirectoryURL = fileManager.homeDirectoryForCurrentUser
        urls.append(homeDirectoryURL.appendingPathComponent(".config/koda/secrets.env"))

        return urls
    }

    static func environmentValue(forKey key: String, in fileContents: String) -> String? {
        for rawLine in fileContents.components(separatedBy: .newlines) {
            let trimmedLine = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedLine.isEmpty, !trimmedLine.hasPrefix("#") else { continue }

            let assignmentLine = trimmedLine.hasPrefix("export ")
                ? String(trimmedLine.dropFirst("export ".count))
                : trimmedLine
            let keyValueParts = assignmentLine.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            guard keyValueParts.count == 2 else { continue }

            let parsedKey = keyValueParts[0].trimmingCharacters(in: .whitespacesAndNewlines)
            guard parsedKey == key else { continue }

            let rawValue = keyValueParts[1].trimmingCharacters(in: .whitespacesAndNewlines)
            return normalizedConfigurationValue(rawValue.trimmingMatchingQuotes())
        }

        return nil
    }

    static func normalizedConfigurationValue(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedValue.isEmpty else { return nil }

        if trimmedValue.hasPrefix("$("), trimmedValue.hasSuffix(")") {
            return nil
        }

        return trimmedValue
    }
}

private extension String {
    nonisolated func trimmingMatchingQuotes() -> String {
        guard count >= 2 else { return self }

        if hasPrefix("\""), hasSuffix("\"") {
            return String(dropFirst().dropLast())
        }

        if hasPrefix("'"), hasSuffix("'") {
            return String(dropFirst().dropLast())
        }

        return self
    }
}
