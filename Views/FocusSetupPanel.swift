import SwiftUI

struct FocusSetupPanel: View {
    @Bindable var store: FocusStore
    @FocusState private var focusedField: FocusField?

    private enum FocusField {
        case goal
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Focus Room")
                    .font(.system(size: 30, weight: .semibold, design: .rounded))
                Text("One room. One goal. One clean start.")
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 10) {
                Label("Today", systemImage: "target")
                    .font(.headline)
                TextField("What is the main goal?", text: $store.goal)
                    .focusRoomTextFieldStyle()
                    .focused($focusedField, equals: .goal)
                    .disabled(isSessionLocked)
                    .opacity(isSessionLocked ? 0.72 : 1)
            }

            VStack(alignment: .leading, spacing: 10) {
                Label("Timer", systemImage: "timer")
                    .font(.headline)
                DurationSelector(
                    selection: store.durationMinutes,
                    isDisabled: store.sessionState == .running || store.sessionState == .paused
                ) { minute in
                    store.updateDuration(minute)
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Label("Ambience", systemImage: "waveform")
                    .font(.headline)
                VStack(spacing: 8) {
                    ForEach(AmbientSound.allCases) { sound in
                        AmbientSoundRow(sound: sound, isSelected: store.selectedSound == sound) {
                            store.selectedSound = sound
                        }
                    }
                }
            }

            Spacer()

            Button {
                if store.sessionState == .running || store.sessionState == .paused {
                    store.togglePause()
                } else {
                    focusedField = nil
                    store.start()
                }
            } label: {
                Label(primaryButtonTitle, systemImage: primaryButtonIcon)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!canUsePrimaryButton)
            .opacity(canUsePrimaryButton ? 1 : 0.45)
        }
        .padding(22)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.white.opacity(0.16), lineWidth: 1)
        }
        .onChange(of: store.sessionState) { _, newState in
            if newState == .running || newState == .paused {
                focusedField = nil
            }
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
        case .idle, .completed: "play.fill"
        case .running: "pause.fill"
        case .paused: "play.fill"
        }
    }

    private var canUsePrimaryButton: Bool {
        store.canStart || store.sessionState == .running || store.sessionState == .paused
    }

    private var isSessionLocked: Bool {
        store.sessionState == .running || store.sessionState == .paused
    }
}

private struct DurationSelector: View {
    let selection: Int
    let isDisabled: Bool
    let select: (Int) -> Void

    private let durations = [15, 25, 35, 50]

    var body: some View {
        HStack(spacing: 2) {
            ForEach(durations, id: \.self) { minute in
                Button {
                    select(minute)
                } label: {
                    Text("\(minute) min")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                        .frame(maxWidth: .infinity, minHeight: 24)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(selection == minute ? .primary : .secondary)
                .background {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(selection == minute ? Color.white.opacity(0.16) : Color.clear)
                }
                .overlay(alignment: .trailing) {
                    if minute != durations.last, selection != minute {
                        Rectangle()
                            .fill(.white.opacity(0.10))
                            .frame(width: 1, height: 14)
                            .padding(.trailing, -1)
                    }
                }
                .disabled(isDisabled)
            }
        }
        .padding(3)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .stroke(.white.opacity(0.08), lineWidth: 1)
        }
        .opacity(isDisabled ? 0.55 : 1)
    }
}

private struct AmbientSoundRow: View {
    let sound: AmbientSound
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: sound.systemImage)
                    .frame(width: 22)
                VStack(alignment: .leading, spacing: 2) {
                    Text(sound.rawValue)
                        .fontWeight(.medium)
                    Text(sound.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.tint)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(10)
        .background(isSelected ? .thinMaterial : .ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(isSelected ? .white.opacity(0.28) : .white.opacity(0.08), lineWidth: 1)
        }
    }
}
