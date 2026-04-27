//
//  KodaTeacherMode.swift
//  leanring-buddy
//
//  Voice-activated teaching mode for interactive repository walkthroughs.
//

import Foundation

enum KodaTeacherModeCommand: Equatable {
    case enter
    case exit
    case continueTeaching
    case none
}

struct KodaTeacherModePrompt {
    let systemPrompt: String
    let userPrompt: String
}

nonisolated enum KodaTeacherMode {
    static let userDefaultsKey = "kodaTeacherModeEnabled"

    static let systemPromptAddendum = """

    universal teacher mode:
    - when teacher mode is active, act as a screen-side teacher for the currently visible subject: codebase, app, document, website, design, workflow, diagram, image, or system.
    - if the user speaks portuguese, respond in portuguese brasileiro.
    - teach one small step at a time: map, purpose, flow, risk, exercise.
    - use the live screenshot as the source of truth for what is currently open.
    - use the teacher guide only as a course map. it may be generated for a repo, folder, document set, or bundled as a fallback. do not pretend you read invisible files.
    - if a relevant folder, file, symbol, sidebar item, terminal prompt, or code region is visible, point at it.
    - if the next target is not visible, point at the nearest visible navigation affordance and tell the user exactly what to open next.
    - for step-by-step teaching, do not dump the whole subject. teach the current visible slice, then give the next screen action and stop.
    - always end teacher-mode replies with either a concrete next action or a tiny exercise, not a yes/no question.
    """

    static func command(for transcript: String) -> KodaTeacherModeCommand {
        let lowercased = transcript.lowercased()

        if containsAny(lowercased, [
            "sair do modo professor",
            "sai do modo professor",
            "desliga modo professor",
            "desativar modo professor",
            "exit teacher mode",
            "stop teaching",
            "leave teacher mode",
        ]) {
            return .exit
        }

        if containsAny(lowercased, [
            "modo professor",
            "teacher mode",
            "me ensina esse projeto",
            "me ensina este projeto",
            "me ensina isso",
            "me ensina essa tela",
            "me ensina este assunto",
            "me explica esse projeto",
            "me explica este projeto",
            "me explica isso",
            "me explica essa tela",
            "me explica esse documento",
            "explica esse código como professor",
            "explica este código como professor",
            "explica como professor",
            "pasta por pasta",
            "passo a passo",
            "folder by folder",
            "walk me through this repo",
            "walk me through this",
            "teach me this repo",
            "teach me this",
        ]) {
            return .enter
        }

        if containsAny(lowercased, ["continua", "continue", "próximo", "proximo", "next", "segue"]) {
            return .continueTeaching
        }

        return .none
    }

    static func makePrompt(
        baseSystemPrompt: String,
        preparedPrompt: KodaPreparedPrompt,
        isTeacherModeActive: Bool,
        didJustEnterTeacherMode: Bool,
        didJustExitTeacherMode: Bool,
        teacherGuide: String
    ) -> KodaTeacherModePrompt {
        if didJustExitTeacherMode {
            return KodaTeacherModePrompt(
                systemPrompt: baseSystemPrompt,
                userPrompt: "teacher mode was just disabled. briefly acknowledge and return to normal koda behavior. user request: \(preparedPrompt.compressedTranscript)"
            )
        }

        guard isTeacherModeActive else {
            return KodaTeacherModePrompt(
                systemPrompt: baseSystemPrompt,
                userPrompt: preparedPrompt.userPromptForClaude
            )
        }

        let activationNote = didJustEnterTeacherMode
            ? "teacher mode was just enabled. start with the repo map and one visible next action."
            : "teacher mode is already active. continue from the user's visible context."

        let userPrompt = """
        \(activationNote)

        user request: \(preparedPrompt.compressedTranscript)
        local intent hint: \(preparedPrompt.intent.rawValue), confidence \(String(format: "%.2f", preparedPrompt.confidence))

        teacher guide:
        \(teacherGuide)
        """

        return KodaTeacherModePrompt(
            systemPrompt: baseSystemPrompt + systemPromptAddendum,
            userPrompt: userPrompt
        )
    }

    private static func containsAny(_ text: String, _ phrases: [String]) -> Bool {
        phrases.contains { text.contains($0) }
    }
}

nonisolated enum KodaTeacherGuideStore {
    private static let maxGuideCharacters = 14_000

    static func currentGuideText() -> String {
        let guideText = loadExternalGuideText()
            ?? loadBundledGuideText()
            ?? fallbackGuideText
        guard guideText.count > maxGuideCharacters else { return guideText }
        return String(guideText.prefix(maxGuideCharacters)) + "\n\n[guide truncated]"
    }

    private static func loadExternalGuideText() -> String? {
        guard let guideURL = AppBundleConfiguration.teacherGuideFileURL() else {
            return nil
        }

        guard let guideText = try? String(contentsOf: guideURL, encoding: .utf8) else {
            KodaLogger.warning("Teacher guide file unreadable")
            return nil
        }

        return """
        Active external teacher guide:
        \(guideURL.path)

        \(guideText)
        """
    }

    private static func loadBundledGuideText() -> String? {
        guard let guideURL = Bundle.main.url(
            forResource: "KodaTeacherMode",
            withExtension: "md",
            subdirectory: "TeachingGuides"
        ) else {
            return nil
        }

        return try? String(contentsOf: guideURL, encoding: .utf8)
    }

    private static let fallbackGuideText = """
    Generic teaching map:
    - Start from the visible editor/sidebar/terminal.
    - Explain the visible subject first: app screen, document, code file, diagram, image, or workflow.
    - If no external guide is configured and the subject is a local folder, ask the user to run: koda-teach /path/to/folder
    - Use the screenshot as live truth and teach one step at a time.
    """
}
