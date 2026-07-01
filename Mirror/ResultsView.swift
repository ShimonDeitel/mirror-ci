import SwiftUI

struct ResultsView: View {
    @EnvironmentObject var appModel: AppModel
    @EnvironmentObject var store: Store
    @State private var showPaywall = false
    @State private var saved = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !appModel.currentCategories.isEmpty {
                categoriesRow
            }

            VStack(alignment: .leading, spacing: 12) {
                Label("Questions to work through", systemImage: "questionmark.circle")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.mirrorAccent)

                ForEach(Array(appModel.currentPrompts.enumerated()), id: \.element.id) { index, prompt in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(index + 1)")
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(width: 22, height: 22)
                            .background(Color.mirrorAccent, in: Circle())
                        Text(prompt.text)
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                }
            }
            .mirrorCard()

            HStack {
                Button {
                    if store.isPro {
                        appModel.saveCurrentToJournal()
                        saved = true
                    } else {
                        Haptics.tap(); showPaywall = true
                    }
                } label: {
                    Label(saved ? "Saved to journal" : "Save to journal", systemImage: saved ? "checkmark" : "square.and.arrow.down")
                }
                .softButton()
                .disabled(saved)

                Spacer()

                Button("Start over") {
                    Haptics.tap()
                    saved = false
                    appModel.currentThought = ""
                    appModel.reset()
                }
                .font(.subheadline)
                .tint(.secondary)
            }
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }

    private var categoriesRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(appModel.currentCategories) { category in
                    HStack(spacing: 6) {
                        Image(systemName: category.sfSymbol)
                        Text(category.title)
                    }
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.mirrorAccent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.mirrorAccent.opacity(0.12), in: Capsule())
                }
            }
        }
    }
}
