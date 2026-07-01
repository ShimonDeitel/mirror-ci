import Foundation

/// Fully on-device library of CBT-style reframing questions.
/// No network call, no AI — a deterministic keyword matcher picks 1-3 relevant
/// distortion categories from the typed thought, then a curated prompt set
/// (category-specific + a few universal ones) is assembled into 3-5 questions.
enum ReframeLibrary {

    // MARK: Category-specific prompts (2 each, hand-written)

    static func prompts(for category: DistortionCategory) -> [String] {
        switch category {
        case .catastrophizing:
            return [
                "What's the most likely outcome here, not the worst-case one?",
                "If this did happen, how would you likely be coping with it a month from now?"
            ]
        case .allOrNothing:
            return [
                "Is there a middle ground between 'perfect' and 'total failure' here?",
                "What's one small piece of this that actually went okay?"
            ]
        case .mindReading:
            return [
                "What evidence do you actually have for what they're thinking?",
                "What's another explanation for their behavior that has nothing to do with you?"
            ]
        case .fortuneTelling:
            return [
                "What would you tell a friend who was predicting this outcome?",
                "Have you predicted something like this before that didn't come true?"
            ]
        case .shouldStatements:
            return [
                "Where did this rule come from, and does it actually apply here?",
                "What would you say instead if you replaced 'should' with 'it would be nice if'?"
            ]
        case .labeling:
            return [
                "Would you call a friend this same label for doing the same thing?",
                "What's a more accurate, specific description of what happened, instead of the label?"
            ]
        case .personalization:
            return [
                "What other factors, outside your control, contributed to this?",
                "What percentage of this is really yours to own?"
            ]
        case .emotionalReasoning:
            return [
                "Is this thought a fact, or a feeling that feels true right now?",
                "What would the evidence say if you set the feeling aside for a moment?"
            ]
        case .discounting:
            return [
                "Why doesn't this good thing count? What's the actual reason?",
                "If someone else did this, would you dismiss it the same way?"
            ]
        case .overgeneralization:
            return [
                "Is this really 'always', or just this one time?",
                "What's a time this pattern did NOT hold true?"
            ]
        }
    }

    // MARK: Universal prompts (used to top up to 3-5 questions)

    static let universalPrompts: [String] = [
        "What evidence do you have for and against this thought?",
        "What would you tell a friend who had this exact thought?",
        "Is this thought a fact or a feeling?",
        "What's the most likely outcome, not the worst-case one?",
        "How much will this matter in a week, a month, a year?",
        "What's a more balanced way to think about this?"
    ]

    // MARK: Matcher

    /// Scans the thought text for category keywords, ranks matches, and returns
    /// the top categories (capped by `maxCategories`). Falls back to a small
    /// generic rotation (seeded by text length, so results feel consistent for
    /// the same input) if no keywords match.
    static func detectCategories(in text: String, maxCategories: Int) -> [DistortionCategory] {
        let lower = text.lowercased()
        var scored: [(DistortionCategory, Int)] = []

        for category in DistortionCategory.defaultOrder {
            let hits = category.keywords.reduce(0) { count, kw in
                lower.contains(kw) ? count + 1 : count
            }
            if hits > 0 { scored.append((category, hits)) }
        }

        if scored.isEmpty {
            // Generic rotation: pick categories deterministically from text length/hash
            // so the same thought always yields the same reframe (no randomness needed).
            let seed = abs(text.hashValue) % DistortionCategory.defaultOrder.count
            let rotated = Array(DistortionCategory.defaultOrder[seed...] + DistortionCategory.defaultOrder[..<seed])
            return Array(rotated.prefix(maxCategories))
        }

        scored.sort { $0.1 > $1.1 }
        return Array(scored.prefix(maxCategories).map { $0.0 })
    }

    /// Builds the final 3-5 prompt set for a given thought.
    /// - Parameters:
    ///   - text: the raw thought the user typed.
    ///   - isPro: Pro unlocks up to 4 detected categories (vs 2 free) for richer variety.
    static func buildSession(for text: String, isPro: Bool) -> (categories: [DistortionCategory], prompts: [ReframePrompt]) {
        let maxCategories = isPro ? 4 : 2
        let categories = detectCategories(in: text, maxCategories: maxCategories)

        var texts: [String] = []
        for category in categories {
            texts.append(contentsOf: prompts(for: category))
        }

        // Always include at least one universal, evidence-based question, and
        // top up to a minimum of 3 / maximum of 5 total prompts.
        var universalIndex = 0
        while texts.count < 3 && universalIndex < universalPrompts.count {
            let candidate = universalPrompts[universalIndex]
            if !texts.contains(candidate) { texts.append(candidate) }
            universalIndex += 1
        }

        // De-duplicate while preserving order, then cap at 5.
        var seen = Set<String>()
        let deduped = texts.filter { seen.insert($0).inserted }
        let capped = Array(deduped.prefix(5))

        return (categories, capped.map { ReframePrompt(text: $0) })
    }
}
