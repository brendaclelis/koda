//
//  SpeechSynthesisClient.swift
//  leanring-buddy
//
//  Provider abstraction for spoken responses. Keeps cloud TTS, local VibeVoice,
//  and macOS fallback behind the same interface.
//

import AVFoundation
import Foundation

@MainActor
protocol SpeechSynthesisClient: AnyObject {
    var displayName: String { get }
    var isPlaying: Bool { get }

    func speakText(_ text: String) async throws
    func stopPlayback()
}

enum SpeechSynthesisProvider: String {
    case vibeVoice = "vibevoice"
    case elevenLabs = "elevenlabs"
    case openAI = "openai"
    case system = "system"

    var displayName: String {
        switch self {
        case .vibeVoice:
            return "VibeVoice Realtime"
        case .elevenLabs:
            return "ElevenLabs"
        case .openAI:
            return "OpenAI TTS"
        case .system:
            return "macOS TTS"
        }
    }
}

@MainActor
enum SpeechSynthesisClientFactory {
    static func makeDefaultClient() -> any SpeechSynthesisClient {
        switch selectedProvider() {
        case .vibeVoice:
            return VibeVoiceTTSClient(
                baseURL: AppBundleConfiguration.vibeVoiceTTSBaseURL(),
                voiceKey: AppBundleConfiguration.vibeVoiceTTSVoiceKey(),
                cfgScale: AppBundleConfiguration.vibeVoiceTTSCfgScale(),
                inferenceSteps: AppBundleConfiguration.vibeVoiceTTSInferenceSteps()
            )
        case .elevenLabs:
            return ElevenLabsTTSClient(
                apiKey: AppBundleConfiguration.elevenLabsAPIKey(),
                voiceID: AppBundleConfiguration.elevenLabsVoiceID()
            )
        case .openAI:
            return OpenAITTSClient(
                apiKey: AppBundleConfiguration.openAIAPIKey(),
                model: AppBundleConfiguration.openAITTSModel(),
                voice: AppBundleConfiguration.openAITTSVoice(),
                baseURL: AppBundleConfiguration.openAIBaseURL()
            )
        case .system:
            return SystemSpeechSynthesisClient()
        }
    }

    static func selectedDisplayName() -> String {
        selectedProvider().displayName
    }

    private static func selectedProvider() -> SpeechSynthesisProvider {
        let rawValue = AppBundleConfiguration.speechSynthesisProviderRawValue()?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        guard let rawValue, !rawValue.isEmpty else {
            return .vibeVoice
        }

        if let provider = SpeechSynthesisProvider(rawValue: rawValue) {
            return provider
        }

        KodaLogger.warning("Unknown TTS provider configured", metadata: ["provider": rawValue])
        return .vibeVoice
    }
}

@MainActor
final class SystemSpeechSynthesisClient: NSObject, SpeechSynthesisClient {
    let displayName = "macOS TTS"
    private let synthesizer = AVSpeechSynthesizer()

    var isPlaying: Bool {
        synthesizer.isSpeaking
    }

    func speakText(_ text: String) async throws {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return }

        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: trimmedText)
        utterance.voice = AVSpeechSynthesisVoice(language: Locale.preferredLanguages.first ?? "en-US")
        synthesizer.speak(utterance)
        KodaLogger.info("System TTS playback started", metadata: ["character_count": "\(trimmedText.count)"])
    }

    func stopPlayback() {
        synthesizer.stopSpeaking(at: .immediate)
    }
}
