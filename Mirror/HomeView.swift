import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appModel: AppModel
    @EnvironmentObject var store: Store
    @FocusState private var fieldFocused: Bool
    @State private var showSettings = false
    @State private var showJournal = false

    var body: some View {
        NavigationStack {
            ZStack {
                MirrorBackground()
                ScrollView {
                    VStack(spacing: 22) {
                        header
                        inputCard
                        if appModel.hasResult {
                            ResultsView()
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        } else {
                            examplesCard
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .padding(.bottom, 30)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("Mirror")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        Haptics.tap(); showJournal = true
                    } label: {
                        Image(systemName: "book.closed")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Haptics.tap(); showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .sheet(isPresented: $showJournal) { JournalView() }
            .animation(.easeOut(duration: 0.25), value: appModel.hasResult)
        }
        .tint(Color.mirrorAccent)
    }

    private var header: some View {
        VStack(spacing: 6) {
            Image(systemName: "circle.hexagongrid")
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(Color.mirrorAccent)
                .padding(.top, 6)
            Text("What's on your mind?")
                .font(.title2.weight(.bold))
            Text("Write down a thought that's bothering you. Mirror will help you look at it from a few different angles.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextEditor(text: $appModel.currentThought)
                .focused($fieldFocused)
                .frame(minHeight: 100, maxHeight: 160)
                .scrollContentBackground(.hidden)
                .padding(10)
                .background(Color.mirrorField, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(alignment: .topLeading) {
                    if appModel.currentThought.isEmpty {
                        Text("e.g. \"I completely bombed that meeting, everyone must think I'm incompetent.\"")
                            .foregroundStyle(.tertiary)
                            .font(.subheadline)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 18)
                            .allowsHitTesting(false)
                    }
                }

            HStack {
                if !appModel.currentThought.isEmpty {
                    Button("Clear") {
                        Haptics.tap()
                        appModel.currentThought = ""
                        appModel.reset()
                    }
                    .font(.subheadline)
                    .tint(.secondary)
                }
                Spacer()
                Button {
                    fieldFocused = false
                    withAnimation { appModel.generateReframe(for: appModel.currentThought) }
                } label: {
                    Text("Reframe this thought")
                }
                .prominentButton()
                .disabled(appModel.currentThought.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityIdentifier("reframe-button")
            }
        }
        .mirrorCard()
    }

    private var examplesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("How it works", systemImage: "sparkles")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.mirrorAccent)
            Text("Mirror looks for common thinking patterns — like assuming the worst, or reading someone's mind — and gives you a short set of questions to work through the thought, one step at a time. Nothing is sent anywhere; it all happens on your device.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .mirrorCard()
    }
}
