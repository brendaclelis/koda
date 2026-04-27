//
//  KodaAnalytics.swift
//  leanring-buddy
//
//  Local-only telemetry shim. This intentionally does not send analytics to
//  third-party services and never stores transcripts, responses, emails, keys,
//  or screen text.
//

import Foundation

nonisolated enum KodaAnalytics {
    static func configure() {
        KodaLogger.info("Analytics configured", metadata: ["mode": "local_only"])
    }

    static func trackAppOpened() {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "unknown"
        KodaLogger.info("App opened", metadata: ["app_version": version])
    }

    static func trackOnboardingStarted() {
        KodaLogger.info("Onboarding started")
    }

    static func trackOnboardingReplayed() {
        KodaLogger.info("Onboarding replayed")
    }

    static func trackOnboardingVideoCompleted() {
        KodaLogger.info("Onboarding video completed")
    }

    static func trackOnboardingDemoTriggered() {
        KodaLogger.info("Onboarding demo triggered")
    }

    static func trackAllPermissionsGranted() {
        KodaLogger.info("All permissions granted")
    }

    static func trackPermissionGranted(permission: String) {
        KodaLogger.info("Permission granted", metadata: ["permission": permission])
    }

    static func trackPushToTalkStarted() {
        KodaLogger.info("Push to talk started")
    }

    static func trackPushToTalkReleased() {
        KodaLogger.info("Push to talk released")
    }

    static func trackUserMessageSent(characterCount: Int, compressedCharacterCount: Int, intent: KodaTaskIntent) {
        KodaLogger.info(
            "User message sent",
            metadata: [
                "character_count": "\(characterCount)",
                "compressed_character_count": "\(compressedCharacterCount)",
                "intent": intent.rawValue
            ]
        )
    }

    static func trackAIResponseReceived(characterCount: Int) {
        KodaLogger.info("AI response received", metadata: ["character_count": "\(characterCount)"])
    }

    static func trackElementPointed(elementLabel: String?) {
        KodaLogger.info("Element pointed", metadata: ["has_label": elementLabel == nil ? "false" : "true"])
    }

    static func trackResponseError(error: String) {
        KodaLogger.error("Response error", metadata: ["error_type": sanitizedErrorType(error)])
    }

    static func trackTTSError(error: String) {
        KodaLogger.error("TTS error", metadata: ["error_type": sanitizedErrorType(error)])
    }

    private static func sanitizedErrorType(_ error: String) -> String {
        let lowercasedError = error.lowercased()
        if lowercasedError.contains("not configured") { return "not_configured" }
        if lowercasedError.contains("api error") { return "api_error" }
        if lowercasedError.contains("network") { return "network_error" }
        if lowercasedError.contains("cancel") { return "cancelled" }
        return "unknown"
    }
}
