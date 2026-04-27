//
//  OpenAITTSClient.swift
//  leanring-buddy
//
//  OpenAI Speech API text-to-speech client. Also works with a compatible
//  gateway when OPENAI_BASE_URL and KODA_GATEWAY_API_KEY are configured.
//

import AVFoundation
import Foundation

@MainActor
final class OpenAITTSClient: SpeechSynthesisClient {
    let displayName = "OpenAI TTS"

    private let apiKey: String?
    private let model: String
    private let voice: String
    private let speechURL: URL
    private let session: URLSession
    private var audioPlayer: AVAudioPlayer?

    init(apiKey: String?, model: String, voice: String, baseURL: URL?) {
        self.apiKey = apiKey?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.model = model.trimmingCharacters(in: .whitespacesAndNewlines)
        self.voice = voice.trimmingCharacters(in: .whitespacesAndNewlines)
        self.speechURL = Self.speechURL(from: baseURL)

        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 120
        configuration.urlCache = nil
        configuration.httpCookieStorage = nil
        self.session = URLSession(configuration: configuration)
    }

    var isPlaying: Bool {
        audioPlayer?.isPlaying ?? false
    }

    func speakText(_ text: String) async throws {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return }
        guard let apiKey, !apiKey.isEmpty else {
            throw NSError(domain: "OpenAITTS", code: -1000, userInfo: [
                NSLocalizedDescriptionKey: "OpenAI TTS is not configured. Set OPENAI_API_KEY or KODA_GATEWAY_API_KEY."
            ])
        }

        var request = URLRequest(url: speechURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("audio/mpeg", forHTTPHeaderField: "Accept")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: [
            "model": model,
            "voice": voice,
            "input": trimmedText
        ])

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NSError(domain: "OpenAITTS", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid response"])
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NSError(domain: "OpenAITTS", code: httpResponse.statusCode, userInfo: [
                NSLocalizedDescriptionKey: "TTS API error (\(httpResponse.statusCode))"
            ])
        }

        let player = try AVAudioPlayer(data: data)
        audioPlayer = player
        player.play()
        KodaLogger.info("OpenAI TTS playback started", metadata: ["audio_kb": "\(data.count / 1024)"])
    }

    func stopPlayback() {
        audioPlayer?.stop()
        audioPlayer = nil
    }

    private static func speechURL(from baseURL: URL?) -> URL {
        guard let baseURL else { return URL(string: "https://api.openai.com/v1/audio/speech")! }
        let raw = baseURL.absoluteString.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        if raw.hasSuffix("/audio/speech") { return baseURL }
        return URL(string: "\(raw)/audio/speech") ?? baseURL
    }
}
