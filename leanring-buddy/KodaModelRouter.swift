//
//  KodaModelRouter.swift
//  leanring-buddy
//
//  Capability-based model routing for universal teaching mode.
//

import Foundation

enum KodaModelProvider: String {
    case anthropic
    case openai
    case google

    var displayName: String {
        switch self {
        case .anthropic: return "Claude"
        case .openai: return "OpenAI"
        case .google: return "Gemini"
        }
    }
}

struct KodaModelRouteDecision {
    let provider: KodaModelProvider
    let model: String
    let reason: String
}

/// A user-selectable provider + model combo shown in the panel picker.
struct KodaModelOption: Identifiable, Hashable {
    let id: String
    let provider: KodaModelProvider
    let model: String
    let label: String
}

extension KodaModelOption {
    static let auto = KodaModelOption(id: "auto", provider: .anthropic, model: "", label: "auto")

    static let all: [KodaModelOption] = [
        auto,
        KodaModelOption(id: "anthropic:sonnet-4-6", provider: .anthropic, model: "claude-sonnet-4-6",   label: "claude · sonnet 4.6"),
        KodaModelOption(id: "anthropic:opus-4-7",   provider: .anthropic, model: "claude-opus-4-7",     label: "claude · opus 4.7"),
        KodaModelOption(id: "openai:gpt-4o",        provider: .openai,    model: "gpt-4o",              label: "gpt · 4o"),
        KodaModelOption(id: "openai:gpt-4o-mini",   provider: .openai,    model: "gpt-4o-mini",         label: "gpt · 4o-mini"),
        KodaModelOption(id: "google:gemini-2.5-pro",   provider: .google, model: "gemini-2.5-pro",   label: "gemini · 2.5 pro"),
        KodaModelOption(id: "google:gemini-2.5-flash", provider: .google, model: "gemini-2.5-flash", label: "gemini · 2.5 flash"),
    ]

    static func find(id: String) -> KodaModelOption {
        all.first(where: { $0.id == id }) ?? .auto
    }
}

nonisolated enum KodaModelRouter {
    static let userSelectedOptionDefaultsKey = "kodaSelectedModelOptionID"

    static func decide(
        preparedPrompt: KodaPreparedPrompt,
        isTeacherModeActive: Bool,
        imageCount: Int,
        defaultAnthropicModel: String
    ) -> KodaModelRouteDecision {
        // User manual override takes precedence over auto routing.
        let selectedID = UserDefaults.standard.string(forKey: userSelectedOptionDefaultsKey) ?? KodaModelOption.auto.id
        if selectedID != KodaModelOption.auto.id {
            let opt = KodaModelOption.find(id: selectedID)
            return KodaModelRouteDecision(provider: opt.provider, model: opt.model, reason: "user_override")
        }

        guard AppBundleConfiguration.teacherModelRoutingEnabled() else {
            return reasoningRoute(reason: "routing_disabled", defaultAnthropicModel: defaultAnthropicModel)
        }

        let text = preparedPrompt.rawTranscript.lowercased()
        if imageCount > 0, isVisualTeachingRequest(text: text, teacherMode: isTeacherModeActive) {
            return visualRoute(reason: "visual_context")
        }

        return reasoningRoute(
            reason: isTeacherModeActive ? "teaching_reasoning" : "general_reasoning",
            defaultAnthropicModel: defaultAnthropicModel
        )
    }

    private static func visualRoute(reason: String) -> KodaModelRouteDecision {
        let provider = KodaModelProvider(
            rawValue: AppBundleConfiguration.teacherVisualProviderRawValue().lowercased()
        ) ?? .google
        return KodaModelRouteDecision(
            provider: provider,
            model: AppBundleConfiguration.teacherVisualModel(),
            reason: reason
        )
    }

    private static func reasoningRoute(reason: String, defaultAnthropicModel: String) -> KodaModelRouteDecision {
        let provider = KodaModelProvider(
            rawValue: AppBundleConfiguration.teacherReasoningProviderRawValue().lowercased()
        ) ?? .anthropic
        return KodaModelRouteDecision(
            provider: provider,
            model: AppBundleConfiguration.teacherReasoningModel(defaultValue: defaultAnthropicModel),
            reason: reason
        )
    }

    private static func isVisualTeachingRequest(text: String, teacherMode: Bool) -> Bool {
        if teacherMode { return true }
        return containsAny(text, [
            "tela", "screen", "imagem", "image", "visual", "interface", "ui", "botão",
            "button", "janela", "window", "onde clico", "aponta", "mostra onde", "olha"
        ])
    }

    private static func containsAny(_ text: String, _ terms: [String]) -> Bool {
        terms.contains { text.contains($0) }
    }
}
