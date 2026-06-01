import SwiftUI

struct ContentView: View {
    @Bindable var store: FocusStore

    var body: some View {
        ZStack {
            FocusBackdrop(sound: store.selectedSound, isRunning: store.isRunning)

            HStack(spacing: 20) {
                FocusSetupPanel(store: store)
                    .frame(width: 300)

                FocusStageView(store: store)
                    .frame(minWidth: 380, maxWidth: .infinity, maxHeight: .infinity)

                FocusChecklistView(store: store)
                    .frame(width: 310)
            }
            .padding(20)
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    store.reset()
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                }
                .disabled(store.sessionState == .idle)

                Button {
                    store.finish()
                } label: {
                    Label("Finish", systemImage: "checkmark.circle")
                }
                .disabled(store.sessionState == .idle)
            }
        }
        .sheet(item: summaryBinding) { summary in
            SummaryView(summary: summary) {
                store.reset()
            }
            .frame(width: 420)
            .presentationBackground(.thinMaterial)
        }
    }

    private var summaryBinding: Binding<FocusSummary?> {
        Binding(
            get: {
                store.lastSummary
            },
            set: { newValue in
                store.lastSummary = newValue
            }
        )
    }
}

extension FocusSummary: Identifiable {
    var id: String {
        "\(goal)-\(endedAt.timeIntervalSince1970)"
    }
}
