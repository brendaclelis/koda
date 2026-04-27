//
//  OpenAICompatibleVisionClient.swift
//  leanring-buddy
//
//  Streaming vision client for OpenAI-compatible chat completions endpoints,
//  including OpenAI, Gemini's OpenAI surface, and vault-gateway style routing.
//

import Foundation

final class OpenAICompatibleVisionClient {
    private let provider: KodaModelProvider
    private let apiKey: String?
    private let endpointURL: URL
    private let session: URLSession
    var model: String

    init(provider: KodaModelProvider, apiKey: String?, model: String, baseURL: URL?) {
        self.provider = provider
        self.apiKey = apiKey?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.model = model
        self.endpointURL = Self.chatCompletionsURL(provider: provider, baseURL: baseURL)

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 120
        config.timeoutIntervalForResource = 300
        config.waitsForConnectivity = true
        config.urlCache = nil
        config.httpCookieStorage = nil
        self.session = URLSession(configuration: config)
    }

    func analyzeImageStreaming(
        images: [(data: Data, label: String)],
        systemPrompt: String,
        conversationHistory: [(userPlaceholder: String, assistantResponse: String)] = [],
        userPrompt: String,
        onTextChunk: @MainActor @Sendable (String) -> Void
    ) async throws -> (text: String, duration: TimeInterval) {
        guard let apiKey, !apiKey.isEmpty else {
            throw NSError(domain: "OpenAICompatibleVisionClient", code: -1000, userInfo: [
                NSLocalizedDescriptionKey: "\(provider.displayName) is not configured. Set provider key or KODA_GATEWAY_API_KEY."
            ])
        }

        let startTime = Date()
        var request = URLRequest(url: endpointURL)
        request.httpMethod = "POST"
        request.timeoutInterval = 120
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("text/event-stream", forHTTPHeaderField: "Accept")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let messages = buildMessages(
            images: images,
            systemPrompt: systemPrompt,
            conversationHistory: conversationHistory,
            userPrompt: userPrompt
        )
        let body: [String: Any] = [
            "model": model,
            "messages": messages,
            "max_tokens": 1024,
            "temperature": 0.4,
            "stream": true
        ]

        let bodyData = try JSONSerialization.data(withJSONObject: body)
        request.httpBody = bodyData
        let payloadMB = Double(bodyData.count) / 1_048_576.0
        KodaLogger.info("Routed model streaming request", metadata: [
            "payload_mb": String(format: "%.1f", payloadMB),
            "image_count": "\(images.count)",
            "model": model,
            "provider": provider.rawValue
        ])

        let (byteStream, response) = try await session.bytes(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NSError(domain: "OpenAICompatibleVisionClient", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid HTTP response"])
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            var lines: [String] = []
            for try await line in byteStream.lines { lines.append(line) }
            throw NSError(domain: "OpenAICompatibleVisionClient", code: httpResponse.statusCode, userInfo: [
                NSLocalizedDescriptionKey: "API error (\(httpResponse.statusCode)): \(Self.sanitizedError(lines.joined(separator: "\n")))"
            ])
        }

        var accumulated = ""
        for try await line in byteStream.lines {
            guard line.hasPrefix("data: ") else { continue }
            let jsonString = String(line.dropFirst(6))
            guard jsonString != "[DONE]" else { break }
            guard let data = jsonString.data(using: .utf8),
                  let payload = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let choices = payload["choices"] as? [[String: Any]],
                  let delta = choices.first?["delta"] as? [String: Any],
                  let content = delta["content"] as? String else { continue }
            accumulated += content
            let snapshot = accumulated
            await onTextChunk(snapshot)
        }

        return (text: accumulated, duration: Date().timeIntervalSince(startTime))
    }

    private func buildMessages(
        images: [(data: Data, label: String)],
        systemPrompt: String,
        conversationHistory: [(userPlaceholder: String, assistantResponse: String)],
        userPrompt: String
    ) -> [[String: Any]] {
        var messages: [[String: Any]] = [["role": "system", "content": systemPrompt]]
        for item in conversationHistory {
            messages.append(["role": "user", "content": item.userPlaceholder])
            messages.append(["role": "assistant", "content": item.assistantResponse])
        }

        var content: [[String: Any]] = []
        for image in images {
            let mediaType = Self.detectImageMediaType(for: image.data)
            content.append(["type": "text", "text": image.label])
            content.append([
                "type": "image_url",
                "image_url": ["url": "data:\(mediaType);base64,\(image.data.base64EncodedString())"]
            ])
        }
        content.append(["type": "text", "text": userPrompt])
        messages.append(["role": "user", "content": content])
        return messages
    }

    private static func chatCompletionsURL(provider: KodaModelProvider, baseURL: URL?) -> URL {
        let fallback: String = provider == .google
            ? "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions"
            : "https://api.openai.com/v1/chat/completions"
        guard let baseURL else { return URL(string: fallback)! }
        let raw = baseURL.absoluteString.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        if raw.hasSuffix("/chat/completions") { return baseURL }
        if provider == .google, raw.hasSuffix("/v1beta") {
            return URL(string: "\(raw)/openai/chat/completions") ?? baseURL
        }
        return URL(string: "\(raw)/chat/completions") ?? baseURL
    }

    private static func detectImageMediaType(for imageData: Data) -> String {
        if [UInt8](imageData.prefix(4)) == [0x89, 0x50, 0x4E, 0x47] { return "image/png" }
        return "image/jpeg"
    }

    private static func sanitizedError(_ value: String) -> String {
        let clipped = String(value.prefix(500))
        return clipped.replacingOccurrences(of: #"Bearer\s+\S+"#, with: "Bearer ***", options: .regularExpression)
    }
}
