//
//  KodaPromptPreprocessor.swift
//  leanring-buddy
//
//  Local prompt compression and intent hints inspired by Luma's offline
//  request pipeline. No model call, no network, no user text logging.
//

import Foundation

enum KodaTaskIntent: String {
    case singleStep = "single_step"
    case multiStep = "multi_step"
    case question = "question"
}

struct KodaPreparedPrompt {
    let rawTranscript: String
    let compressedTranscript: String
    let intent: KodaTaskIntent
    let confidence: Double

    var userPromptForClaude: String {
        """
        user request: \(compressedTranscript)
        local intent hint: \(intent.rawValue), confidence \(String(format: "%.2f", confidence))
        """
    }
}

nonisolated enum KodaPromptPreprocessor {
    static func prepare(_ rawTranscript: String) -> KodaPreparedPrompt {
        let compressedTranscript = compress(rawTranscript)
        let classification = classify(compressedTranscript)
        return KodaPreparedPrompt(
            rawTranscript: rawTranscript,
            compressedTranscript: compressedTranscript,
            intent: classification.intent,
            confidence: classification.confidence
        )
    }

    private static func compress(_ rawTranscript: String) -> String {
        let multiWordFillers = [
            "i was wondering", "would you mind", "is it possible to",
            "can you please", "could you please", "i need to", "i want to",
            "help me", "sort of", "kind of"
        ]
        let singleWordFillers: Set<String> = [
            "um", "uh", "like", "please", "basically", "actually",
            "okay", "alright", "right", "hey", "koda", "can",
            "could", "would", "mind"
        ]

        var text = rawTranscript.lowercased()
        for filler in multiWordFillers {
            text = text.replacingOccurrences(of: filler, with: " ")
        }

        let filteredWords = text.components(separatedBy: .whitespaces).filter { word in
            let cleanWord = word.trimmingCharacters(in: .punctuationCharacters)
            return !cleanWord.isEmpty && !singleWordFillers.contains(cleanWord)
        }

        let compressedTranscript = filteredWords.joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return compressedTranscript.isEmpty ? rawTranscript : compressedTranscript
    }

    private static func classify(_ text: String) -> (intent: KodaTaskIntent, confidence: Double) {
        let lowercased = text.lowercased()
        let wordCount = lowercased.split(separator: " ").count

        let multiStepPhrases = [
            "how to", "how do i", "how can i", "step by step",
            "walk me through", "show me how", "tell me how to",
            "set up", "configure", "install", "compress", "zip",
            "back up", "transfer", "rename", "export", "import",
            "and go", "and open", "and click", "and type", "then go",
            "then open", "then click", "then type"
        ]
        let multiStepMatches = multiStepPhrases.filter { lowercased.contains($0) }.count
        if multiStepMatches > 0 && wordCount >= 3 {
            return (.multiStep, min(0.65 + Double(multiStepMatches) * 0.1, 0.9))
        }

        let actionVerbs = [
            "open", "go to", "navigate", "click", "find", "type",
            "search", "select", "download", "save", "close", "launch"
        ]
        let actionVerbCount = actionVerbs.filter { lowercased.contains($0) }.count
        if actionVerbCount >= 2 && wordCount >= 4 {
            return (.multiStep, 0.8)
        }

        let questionPhrases = [
            "what is", "what are", "what does", "what's", "why is",
            "why does", "explain", "tell me about", "define", "describe"
        ]
        if questionPhrases.contains(where: { lowercased.hasPrefix($0) || lowercased.contains($0) }) {
            return (.question, 0.8)
        }

        return (.singleStep, 0.55)
    }
}
