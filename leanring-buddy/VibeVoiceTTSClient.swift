//
//  VibeVoiceTTSClient.swift
//  leanring-buddy
//
//  Local VibeVoice Realtime TTS client. Talks to the official demo server's
//  websocket endpoint and plays the returned PCM16 audio as a WAV buffer.
//

import AVFoundation
import Foundation

struct VibeVoiceTTSClientError: LocalizedError {
    let message: String

    var errorDescription: String? {
        message
    }
}

@MainActor
final class VibeVoiceTTSClient: SpeechSynthesisClient {
    let displayName = "VibeVoice Realtime"

    private let baseURL: URL
    private let voiceKey: String?
    private let cfgScale: Double
    private let inferenceSteps: Int
    private let sampleRate = 24_000
    private let session: URLSession

    private var activeWebSocketTask: URLSessionWebSocketTask?
    private var audioPlayer: AVAudioPlayer?

    init(baseURL: URL, voiceKey: String?, cfgScale: Double, inferenceSteps: Int) {
        self.baseURL = baseURL
        self.voiceKey = voiceKey?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.cfgScale = cfgScale
        self.inferenceSteps = inferenceSteps

        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 180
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

        stopPlayback()

        let streamURL = try makeStreamURL(text: trimmedText)
        let webSocketTask = session.webSocketTask(with: streamURL)
        activeWebSocketTask = webSocketTask
        webSocketTask.resume()

        KodaLogger.info("VibeVoice TTS request started", metadata: [
            "character_count": "\(trimmedText.count)",
            "voice": voiceKey ?? "default"
        ])

        let pcm16Audio = try await receivePCM16Audio(from: webSocketTask)
        try Task.checkCancellation()

        guard !pcm16Audio.isEmpty else {
            throw VibeVoiceTTSClientError(
                message: "VibeVoice returned no audio. Is the local VibeVoice server healthy?"
            )
        }

        activeWebSocketTask = nil
        let wavData = PCM16WaveFile.makeWAVData(
            pcm16LittleEndian: pcm16Audio,
            sampleRate: sampleRate
        )
        let player = try AVAudioPlayer(data: wavData)
        audioPlayer = player
        player.prepareToPlay()
        player.play()

        KodaLogger.info("VibeVoice TTS playback started", metadata: ["audio_kb": "\(pcm16Audio.count / 1024)"])
    }

    func stopPlayback() {
        activeWebSocketTask?.cancel(with: .goingAway, reason: nil)
        activeWebSocketTask = nil
        audioPlayer?.stop()
        audioPlayer = nil
    }

    private func makeStreamURL(text: String) throws -> URL {
        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw VibeVoiceTTSClientError(message: "Invalid VibeVoice base URL: \(baseURL.absoluteString)")
        }

        components.scheme = websocketScheme(from: components.scheme)
        components.path = streamPath(from: components.path)

        var queryItems = [
            URLQueryItem(name: "text", value: text),
            URLQueryItem(name: "cfg", value: String(format: "%.3f", cfgScale)),
            URLQueryItem(name: "steps", value: "\(inferenceSteps)")
        ]

        if let voiceKey, !voiceKey.isEmpty {
            queryItems.append(URLQueryItem(name: "voice", value: voiceKey))
        }

        components.queryItems = queryItems

        guard let streamURL = components.url else {
            throw VibeVoiceTTSClientError(message: "Failed to build VibeVoice websocket URL.")
        }

        return streamURL
    }

    private func websocketScheme(from scheme: String?) -> String {
        switch scheme?.lowercased() {
        case "https", "wss":
            return "wss"
        default:
            return "ws"
        }
    }

    private func streamPath(from path: String) -> String {
        let normalizedPath = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard !normalizedPath.isEmpty else { return "/stream" }
        guard normalizedPath != "stream", !normalizedPath.hasSuffix("/stream") else {
            return "/\(normalizedPath)"
        }
        return "/\(normalizedPath)/stream"
    }

    private func receivePCM16Audio(from webSocketTask: URLSessionWebSocketTask) async throws -> Data {
        var audioData = Data()

        while !Task.isCancelled {
            do {
                let message = try await webSocketTask.receive()
                switch message {
                case .data(let chunk):
                    audioData.append(chunk)
                case .string(let serverMessage):
                    handleServerMessage(serverMessage)
                @unknown default:
                    KodaLogger.warning("VibeVoice TTS received unknown websocket message")
                }
            } catch {
                if audioData.isEmpty {
                    throw VibeVoiceTTSClientError(
                        message: "VibeVoice websocket failed before audio arrived: \(error.localizedDescription)"
                    )
                }
                break
            }
        }

        return audioData
    }

    private func handleServerMessage(_ message: String) {
        guard let data = message.data(using: .utf8),
              let jsonObject = try? JSONSerialization.jsonObject(with: data),
              let payload = jsonObject as? [String: Any],
              let event = payload["event"] as? String else {
            return
        }

        if event == "backend_error" || event == "generation_error" {
            KodaLogger.error("VibeVoice TTS server error", metadata: ["event": event])
        }
    }
}
