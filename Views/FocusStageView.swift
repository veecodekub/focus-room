import SwiftUI

struct FocusStageView: View {
    @Bindable var store: FocusStore

    var body: some View {
        VStack(spacing: 22) {
            Spacer(minLength: 12)

            VStack(spacing: 12) {
                Text(statusText)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(1.2)

                Text(store.goal.isEmpty ? "Choose today's focus" : store.goal)
                    .font(.system(size: 38, weight: .semibold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.72)
                    .frame(maxWidth: 540)
            }

            ZStack {
                Circle()
                    .stroke(.white.opacity(0.12), lineWidth: 18)
                Circle()
                    .trim(from: 0, to: store.progress)
                    .stroke(
                        AngularGradient(colors: [.white, .cyan, .mint, .white], center: .center),
                        style: StrokeStyle(lineWidth: 18, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.snappy(duration: 0.45), value: store.progress)

                VStack(spacing: 8) {
                    Text(store.timeText)
                        .font(.system(size: 74, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                    Label(store.selectedSound.rawValue, systemImage: store.selectedSound.systemImage)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 270, height: 270)
            .padding(24)
            .background(.ultraThinMaterial, in: Circle())
            .overlay {
                Circle().stroke(.white.opacity(0.18), lineWidth: 1)
            }

            HStack(spacing: 12) {
                Button {
                    if store.sessionState == .idle || store.sessionState == .completed {
                        store.start()
                    } else {
                        store.togglePause()
                    }
                } label: {
                    Label(primaryButtonTitle, systemImage: primaryButtonIcon)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .disabled(!canUsePrimaryButton)
                .opacity(canUsePrimaryButton ? 1 : 0.45)

                Button {
                    store.finish()
                } label: {
                    Label("Done", systemImage: "checkmark")
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .disabled(store.sessionState == .idle)
                .opacity(store.sessionState == .idle ? 0.45 : 1)
            }

            Spacer(minLength: 12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.white.opacity(0.18), lineWidth: 1)
        }
    }

    private var statusText: String {
        switch store.sessionState {
        case .idle: "Ready"
        case .running: "In focus"
        case .paused: "Paused"
        case .completed: "Session complete"
        }
    }

    private var primaryButtonTitle: String {
        switch store.sessionState {
        case .idle, .completed: "Start Focus"
        case .running: "Pause"
        case .paused: "Resume"
        }
    }

    private var primaryButtonIcon: String {
        switch store.sessionState {
        case .idle, .completed, .paused: "play.fill"
        case .running: "pause.fill"
        }
    }

    private var canUsePrimaryButton: Bool {
        store.canStart || store.sessionState == .running || store.sessionState == .paused
    }
}
