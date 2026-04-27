//
//  AppBundleConfiguration.swift
//  leanring-buddy
//
//  Shared helper for runtime configuration. Secrets are resolved from user
//  defaults, app/launch configuration, or an external local secrets file.
//

import Foundation

nonisolated enum AppBundleConfiguration {
    static let appDisplayName = "Koda"
    static let explicitSecretsFileEnvironmentKey = "KODA_SECRETS_FILE"

    static let userGatewayAPIKeyDefaultsKey = "kodaGatewayAPIKey"
    static let userGatewayBaseURLDefaultsKey = "kodaGatewayBaseURL"
    static let userAnthropicAPIKeyDefaultsKey = "kodaAnthropicAPIKey"
    static let userAnthropicBaseURLDefaultsKey = "kodaAnthropicBaseURL"
    static let userOpenAIAPIKeyDefaultsKey = "kodaOpenAIAPIKey"
    static let userOpenAIBaseURLDefaultsKey = "kodaOpenAIBaseURL"
    static let userGeminiAPIKeyDefaultsKey = "kodaGeminiAPIKey"
    static let userGeminiBaseURLDefaultsKey = "kodaGeminiBaseURL"
    static let userAssemblyAIAPIKeyDefaultsKey = "kodaAssemblyAIAPIKey"
    static let userElevenLabsAPIKeyDefaultsKey = "kodaElevenLabsAPIKey"
    static let userElevenLabsVoiceIDDefaultsKey = "kodaElevenLabsVoiceID"
    static let userSpeechSynthesisProviderDefaultsKey = "kodaSpeechSynthesisProvider"
    static let userTeacherGuideFileDefaultsKey = "kodaTeacherGuideFile"
    static let userVibeVoiceTTSBaseURLDefaultsKey = "kodaVibeVoiceTTSBaseURL"
    static let userVibeVoiceTTSVoiceKeyDefaultsKey = "kodaVibeVoiceTTSVoiceKey"
    static let userVoiceTranscriptionProviderDefaultsKey = "kodaVoiceTranscriptionProvider"

    static func anthropicAPIKey() -> String? {
        userDefaultsValue(forKey: userAnthropicAPIKeyDefaultsKey)
            ?? stringValue(forKey: "AnthropicAPIKey", environmentKeys: ["ANTHROPIC_API_KEY"])
            ?? localDevelopmentEnvironmentValue(forKey: "ANTHROPIC_API_KEY")
            ?? gatewayAPIKey()
    }

    static func openAIAPIKey() -> String? {
        userDefaultsValue(forKey: userOpenAIAPIKeyDefaultsKey)
            ?? stringValue(forKey: "OpenAIAPIKey", environmentKeys: ["OPENAI_API_KEY"])
            ?? localDevelopmentEnvironmentValue(forKey: "OPENAI_API_KEY")
            ?? gatewayAPIKey()
    }

    static func gatewayAPIKey() -> String? {
        userDefaultsValue(forKey: userGatewayAPIKeyDefaultsKey)
            ?? stringValue(forKey: "KodaGatewayAPIKey", environmentKeys: ["KODA_GATEWAY_API_KEY"])
            ?? localDevelopmentEnvironmentValue(forKey: "KODA_GATEWAY_API_KEY")
    }

    static func anthropicBaseURL() -> URL? {
        urlFromUserDefaults(forKey: userAnthropicBaseURLDefaultsKey)
            ?? gatewayProviderURL(suffix: "anthropic")
            ?? providerBaseURL(infoKey: "AnthropicBaseURL", environmentKey: "ANTHROPIC_BASE_URL")
    }

    static func openAIBaseURL() -> URL? {
        urlFromUserDefaults(forKey: userOpenAIBaseURLDefaultsKey)
            ?? gatewayProviderURL(suffix: "openai")
            ?? providerBaseURL(infoKey: "OpenAIBaseURL", environmentKey: "OPENAI_BASE_URL")
    }

    static func geminiBaseURL() -> URL? {
        urlFromUserDefaults(forKey: userGeminiBaseURLDefaultsKey)
            ?? gatewayProviderURL(suffix: "gemini")
            ?? providerBaseURL(infoKey: "GeminiBaseURL", environmentKey: "GEMINI_BASE_URL")
    }

    private static func urlFromUserDefaults(forKey key: String) -> URL? {
        guard let raw = userDefaultsValue(forKey: key) else { return nil }
        return URL(string: raw.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    private static func gatewayProviderURL(suffix: String) -> URL? {
        guard let raw = userDefaultsValue(forKey: userGatewayBaseURLDefaultsKey) else { return nil }
        let trimmedURL = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let stripped = trimmedURL.hasSuffix("/") ? String(trimmedURL.dropLast()) : trimmedURL
        return URL(string: "\(stripped)/\(suffix)")
    }

    static func geminiAPIKey() -> String? {
        userDefaultsValue(forKey: userGeminiAPIKeyDefaultsKey)
            ?? stringValue(forKey: "GeminiAPIKey", environmentKeys: ["GEMINI_API_KEY", "GOOGLE_API_KEY"])
            ?? localDevelopmentEnvironmentValue(forKey: "GEMINI_API_KEY")
            ?? localDevelopmentEnvironmentValue(forKey: "GOOGLE_API_KEY")
            ?? gatewayAPIKey()
    }

    static func assemblyAIAPIKey() -> String? {
        userDefaultsValue(forKey: userAssemblyAIAPIKeyDefaultsKey)
            ?? stringValue(forKey: "AssemblyAIAPIKey", environmentKeys: ["ASSEMBLYAI_API_KEY", "ASSEMBLY_AI_API_KEY"])
            ?? localDevelopmentEnvironmentValue(forKey: "ASSEMBLYAI_API_KEY")
            ?? localDevelopmentEnvironmentValue(forKey: "ASSEMBLY_AI_API_KEY")
    }

    static func elevenLabsAPIKey() -> String? {
        userDefaultsValue(forKey: userElevenLabsAPIKeyDefaultsKey)
            ?? stringValue(forKey: "ElevenLabsAPIKey", environmentKeys: ["ELEVENLABS_API_KEY"])
            ?? localDevelopmentEnvironmentValue(forKey: "ELEVENLABS_API_KEY")
    }

    static func elevenLabsVoiceID() -> String {
        userDefaultsValue(forKey: userElevenLabsVoiceIDDefaultsKey)
            ?? stringValue(forKey: "ElevenLabsVoiceID", environmentKeys: ["ELEVENLABS_VOICE_ID"])
            ?? localDevelopmentEnvironmentValue(forKey: "ELEVENLABS_VOICE_ID")
            ?? "kPzsL2i3teMYv0FxEYQ6"
    }

    static func speechSynthesisProviderRawValue() -> String? {
        userDefaultsValue(forKey: userSpeechSynthesisProviderDefaultsKey)
            ?? stringValue(forKey: "SpeechSynthesisProvider")
            ?? localDevelopmentEnvironmentValue(forKey: "SPEECH_SYNTHESIS_PROVIDER")
            ?? localDevelopmentEnvironmentValue(forKey: "TTS_PROVIDER")
    }

    static func vibeVoiceTTSBaseURL() -> URL {
        let rawURLString = userDefaultsValue(forKey: userVibeVoiceTTSBaseURLDefaultsKey)
            ?? stringValue(forKey: "VibeVoiceTTSBaseURL", environmentKeys: ["VIBEVOICE_TTS_BASE_URL"])
            ?? localDevelopmentEnvironmentValue(forKey: "VIBEVOICE_TTS_BASE_URL")
            ?? "http://127.0.0.1:3000"

        return URL(string: rawURLString) ?? URL(string: "http://127.0.0.1:3000")!
    }

    static func vibeVoiceTTSVoiceKey() -> String? {
        userDefaultsValue(forKey: userVibeVoiceTTSVoiceKeyDefaultsKey)
            ?? stringValue(forKey: "VibeVoiceTTSVoice", environmentKeys: ["VIBEVOICE_TTS_VOICE"])
            ?? localDevelopmentEnvironmentValue(forKey: "VIBEVOICE_TTS_VOICE")
    }

    static func vibeVoiceTTSCfgScale() -> Double {
        numberValue(
            forKey: "VIBEVOICE_TTS_CFG",
            defaultValue: 1.5,
            minimumValue: 0.1
        )
    }

    static func vibeVoiceTTSInferenceSteps() -> Int {
        Int(numberValue(
            forKey: "VIBEVOICE_TTS_STEPS",
            defaultValue: 5,
            minimumValue: 1
        ))
    }

    static func openAITTSModel() -> String {
        stringValue(forKey: "OpenAITTSModel", environmentKeys: ["OPENAI_TTS_MODEL"])
            ?? localDevelopmentEnvironmentValue(forKey: "OPENAI_TTS_MODEL")
            ?? "gpt-4o-mini-tts"
    }

    static func openAITTSVoice() -> String {
        stringValue(forKey: "OpenAITTSVoice", environmentKeys: ["OPENAI_TTS_VOICE"])
            ?? localDevelopmentEnvironmentValue(forKey: "OPENAI_TTS_VOICE")
            ?? "coral"
    }

    static func teacherModelRoutingEnabled() -> Bool {
        boolValue(forKey: "KODA_TEACHER_MODEL_ROUTING", defaultValue: true)
    }

    static func teacherVisualProviderRawValue() -> String {
        stringValue(forKey: "TeacherVisualProvider", environmentKeys: ["KODA_TEACHER_VISUAL_PROVIDER"])
            ?? localDevelopmentEnvironmentValue(forKey: "KODA_TEACHER_VISUAL_PROVIDER")
            ?? "google"
    }

    static func teacherVisualModel() -> String {
        stringValue(forKey: "TeacherVisualModel", environmentKeys: ["KODA_TEACHER_VISUAL_MODEL"])
            ?? localDevelopmentEnvironmentValue(forKey: "KODA_TEACHER_VISUAL_MODEL")
            ?? "gemini-2.5-flash"
    }

    static func teacherReasoningProviderRawValue() -> String {
        stringValue(forKey: "TeacherReasoningProvider", environmentKeys: ["KODA_TEACHER_REASONING_PROVIDER"])
            ?? localDevelopmentEnvironmentValue(forKey: "KODA_TEACHER_REASONING_PROVIDER")
            ?? "anthropic"
    }

    static func teacherReasoningModel(defaultValue: String = "claude-sonnet-4-6") -> String {
        stringValue(forKey: "TeacherReasoningModel", environmentKeys: ["KODA_TEACHER_REASONING_MODEL"])
            ?? localDevelopmentEnvironmentValue(forKey: "KODA_TEACHER_REASONING_MODEL")
            ?? defaultValue
    }

    static func assemblyAITokenProxyURLString() -> String? {
        stringValue(forKey: "AssemblyAITokenProxyURL", environmentKeys: ["ASSEMBLYAI_TOKEN_PROXY_URL"])
            ?? localDevelopmentEnvironmentValue(forKey: "ASSEMBLYAI_TOKEN_PROXY_URL")
    }

    static func voiceTranscriptionProviderRawValue() -> String? {
        userDefaultsValue(forKey: userVoiceTranscriptionProviderDefaultsKey)
            ?? stringValue(forKey: "VoiceTranscriptionProvider")
            ?? localDevelopmentEnvironmentValue(forKey: "VOICE_TRANSCRIPTION_PROVIDER")
    }

    static func teacherGuideFileURL() -> URL? {
        if let rawPath = userDefaultsValue(forKey: userTeacherGuideFileDefaultsKey)
            ?? stringValue(forKey: "TeacherGuideFile", environmentKeys: ["KODA_TEACHER_GUIDE_FILE"])
            ?? localDevelopmentEnvironmentValue(forKey: "KODA_TEACHER_GUIDE_FILE") {
            return URL(fileURLWithPath: NSString(string: rawPath).expandingTildeInPath)
        }

        let defaultGuideURL = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".config/koda/current-teacher-guide.md")

        guard FileManager.default.fileExists(atPath: defaultGuideURL.path) else {
            return nil
        }

        return defaultGuideURL
    }
}
