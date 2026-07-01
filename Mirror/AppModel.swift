import Foundation
import SwiftUI

/// Drives the reframe flow end to end. Entirely on-device: no network calls.
/// Journal (Pro-only) is persisted to UserDefaults as a small JSON blob — plenty
/// for a lightweight personal log with no backend.
@MainActor
final class AppModel: ObservableObject {
    weak var store: Store?

    @Published var currentThought: String = ""
    @Published var currentCategories: [DistortionCategory] = []
    @Published var currentPrompts: [ReframePrompt] = []
    @Published var hasResult = false
    @Published var journal: [ReframeSession] = []

    private let kJournalKey = "mirror.journal.sessions"

    init() {
        loadJournal()
    }

    var isPro: Bool { store?.isPro == true }

    // MARK: Reframe flow

    func generateReframe(for text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let session = ReframeLibrary.buildSession(for: trimmed, isPro: isPro)
        currentThought = trimmed
        currentCategories = session.categories
        currentPrompts = session.prompts
        hasResult = true
        Haptics.success()
    }

    func reset() {
        currentThought = ""
        currentCategories = []
        currentPrompts = []
        hasResult = false
    }

    // MARK: Journal (Pro)

    func saveCurrentToJournal() {
        guard isPro, hasResult else { return }
        let entry = ReframeSession(thought: currentThought, categories: currentCategories, prompts: currentPrompts)
        journal.insert(entry, at: 0)
        persistJournal()
        Haptics.tap()
    }

    func deleteJournalEntries(at offsets: IndexSet) {
        journal.remove(atOffsets: offsets)
        persistJournal()
    }

    private func loadJournal() {
        guard let data = UserDefaults.standard.data(forKey: kJournalKey),
              let decoded = try? JSONDecoder().decode([ReframeSession].self, from: data) else { return }
        journal = decoded
    }

    private func persistJournal() {
        guard let data = try? JSONEncoder().encode(journal) else { return }
        UserDefaults.standard.set(data, forKey: kJournalKey)
    }
}
