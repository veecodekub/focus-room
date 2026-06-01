import SwiftUI

struct SummaryView: View {
    let summary: FocusSummary
    let reset: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 22) {
            Image(systemName: "sparkles")
                .font(.system(size: 42))
                .foregroundStyle(.tint)

            VStack(spacing: 8) {
                Text("Focus Complete")
                    .font(.title.bold())
                Text(summary.goal)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Grid(horizontalSpacing: 18, verticalSpacing: 14) {
                GridRow {
                    SummaryMetric(title: "Focused", value: "\(summary.minutesFocused) min")
                    SummaryMetric(title: "Planned", value: "\(summary.minutesPlanned) min")
                }
                GridRow {
                    SummaryMetric(title: "Tasks", value: "\(summary.completedTasks)/\(summary.totalTasks)")
                    SummaryMetric(title: "Ended", value: FocusFormatters.summaryTime.string(from: summary.endedAt))
                }
            }

            Label(summary.ambientSound.rawValue, systemImage: summary.ambientSound.systemImage)
                .foregroundStyle(.secondary)

            Button {
                dismiss()
                reset()
            } label: {
                Label("Prepare Next Room", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(28)
    }
}

private struct SummaryMetric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.bold())
                .monospacedDigit()
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 74)
        .padding(.horizontal, 12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
