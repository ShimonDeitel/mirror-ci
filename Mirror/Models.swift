import Foundation

// MARK: - Cognitive distortion categories

/// A curated, on-device taxonomy of common cognitive distortions (CBT terminology,
/// non-clinical framing). No network calls, no AI — a deterministic keyword matcher
/// picks the most relevant categories, each with its own hand-written reframing prompts.
enum DistortionCategory: String, CaseIterable, Identifiable, Codable {
    case catastrophizing
    case allOrNothing
    case mindReading
    case fortuneTelling
    case shouldStatements
    case labeling
    case personalization
    case emotionalReasoning
    case discounting
    case overgeneralization

    var id: String { rawValue }

    var title: String {
        switch self {
        case .catastrophizing: return "Catastrophizing"
        case .allOrNothing: return "All-or-Nothing Thinking"
        case .mindReading: return "Mind Reading"
        case .fortuneTelling: return "Fortune Telling"
        case .shouldStatements: return "Should Statements"
        case .labeling: return "Labeling"
        case .personalization: return "Personalization"
        case .emotionalReasoning: return "Emotional Reasoning"
        case .discounting: return "Discounting the Positive"
        case .overgeneralization: return "Overgeneralization"
        }
    }

    var summary: String {
        switch self {
        case .catastrophizing: return "Jumping to the worst possible outcome."
        case .allOrNothing: return "Seeing things in absolute, black-and-white terms."
        case .mindReading: return "Assuming you know what someone else is thinking."
        case .fortuneTelling: return "Predicting the future will turn out badly."
        case .shouldStatements: return "Holding yourself to a rigid rule of how things 'should' be."
        case .labeling: return "Attaching a harsh, fixed label to yourself or someone else."
        case .personalization: return "Taking the blame for something outside your control."
        case .emotionalReasoning: return "Treating a feeling as proof of a fact."
        case .discounting: return "Dismissing something good as if it doesn't count."
        case .overgeneralization: return "Turning a single event into a permanent pattern."
        }
    }

    var sfSymbol: String {
        switch self {
        case .catastrophizing: return "exclamationmark.triangle"
        case .allOrNothing: return "square.righthalf.filled"
        case .mindReading: return "person.fill.questionmark"
        case .fortuneTelling: return "sparkles"
        case .shouldStatements: return "checklist"
        case .labeling: return "tag"
        case .personalization: return "person.crop.circle.badge.exclamationmark"
        case .emotionalReasoning: return "heart.text.square"
        case .discounting: return "minus.circle"
        case .overgeneralization: return "arrow.triangle.branch"
        }
    }

    /// Keyword/phrase triggers used by the on-device matcher. Kept simple and
    /// generic on purpose — this is a curated heuristic, not an ML model.
    var keywords: [String] {
        switch self {
        case .catastrophizing:
            return ["disaster", "ruined", "worst", "catastrophe", "terrible", "can't handle", "unbearable", "end of the world", "everything is falling apart"]
        case .allOrNothing:
            return ["always", "never", "everything", "nothing ever", "complete failure", "totally", "every time", "no matter what"]
        case .mindReading:
            return ["they think", "she thinks", "he thinks", "they must think", "everyone thinks", "they hate", "they don't like", "judging me", "they're annoyed"]
        case .fortuneTelling:
            return ["going to fail", "won't work out", "it will never", "i'll never", "no point", "doomed", "it's hopeless", "not going to happen"]
        case .shouldStatements:
            return ["should have", "shouldn't have", "must be", "have to be", "supposed to", "ought to", "i should"]
        case .labeling:
            return ["i'm so stupid", "i'm a failure", "i'm worthless", "i'm useless", "i'm a loser", "i'm broken", "i'm a bad person"]
        case .personalization:
            return ["my fault", "because of me", "i caused", "i ruined it", "it's on me", "i'm to blame"]
        case .emotionalReasoning:
            return ["i feel like", "i feel that", "it feels true", "i just know", "my gut says"]
        case .discounting:
            return ["doesn't count", "just luck", "anyone could", "wasn't a big deal", "not that good", "just being nice"]
        case .overgeneralization:
            return ["this always happens", "story of my life", "typical", "as usual", "every single time"]
        }
    }

    /// Free-tier categories (always available). Extra categories unlock with Pro,
    /// though the matcher still uses all categories internally — Pro only affects
    /// how many distinct categories a single reframe session can surface.
    static let freeCategoryLimit = 3

    static var defaultOrder: [DistortionCategory] {
        [.catastrophizing, .allOrNothing, .mindReading, .fortuneTelling, .shouldStatements,
         .labeling, .personalization, .emotionalReasoning, .discounting, .overgeneralization]
    }
}

// MARK: - Reframe prompt

struct ReframePrompt: Identifiable {
    let id = UUID()
    let text: String
}

// MARK: - Reframe session result

struct ReframeSession: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    let thought: String
    let categories: [String]   // DistortionCategory rawValues detected
    let promptTexts: [String]  // snapshot of prompts shown, for journal display

    init(thought: String, categories: [DistortionCategory], prompts: [ReframePrompt]) {
        self.id = UUID()
        self.date = Date()
        self.thought = thought
        self.categories = categories.map { $0.rawValue }
        self.promptTexts = prompts.map { $0.text }
    }
}
