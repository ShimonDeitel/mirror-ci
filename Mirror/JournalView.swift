import SwiftUI

/// Pro-only private, on-device journal of past reframe sessions.
struct JournalView: View {
    @EnvironmentObject var appModel: AppModel
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            Group {
                if !store.isPro {
                    lockedState
                } else if appModel.journal.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(appModel.journal) { session in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(session.thought)
                                    .font(.subheadline.weight(.semibold))
                                    .lineLimit(3)
                                Text(session.date, style: .date)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                if let firstCategory = session.categories.first {
                                    Text(DistortionCategory(rawValue: firstCategory)?.title ?? firstCategory)
                                        .font(.caption)
                                        .foregroundStyle(Color.mirrorAccent)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete { appModel.deleteJournalEntries(at: $0) }
                    }
                }
            }
            .navigationTitle("Journal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } }
            }
            .sheet(isPresented: $showPaywall) { PaywallView() }
        }
        .tint(Color.mirrorAccent)
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "book.closed")
                .font(.system(size: 36))
                .foregroundStyle(.secondary)
            Text("No saved reframes yet")
                .font(.headline)
            Text("When you work through a thought, tap Save to journal to keep it here.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var lockedState: some View {
        VStack(spacing: 14) {
            Image(systemName: "lock")
                .font(.system(size: 36))
                .foregroundStyle(.secondary)
            Text("Journal is a Pro feature")
                .font(.headline)
            Text("Save past reframes privately on your device and revisit them any time.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button("Unlock Mirror Pro") { showPaywall = true }
                .prominentButton()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
