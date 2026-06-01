import SwiftUI

struct FocusChecklistView: View {
    @Bindable var store: FocusStore
    private let composerHeight: CGFloat = 36

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("Todo List", systemImage: "checklist")
                    .font(.headline)
                Spacer()
                Text("\(store.completedTaskCount)/\(store.tasks.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            HStack(spacing: 8) {
                TextField("Add a tiny next step", text: $store.newTaskTitle)
                    .focusRoomTextFieldStyle()
                    .onSubmit(store.addTask)

                AddTaskButton(size: composerHeight, isEnabled: store.canAddTask) {
                    store.addTask()
                }
            }
            .frame(height: composerHeight)

            ScrollView {
                VStack(spacing: 8) {
                    ForEach($store.tasks) { $task in
                        ChecklistRow(task: $task) {
                            store.removeTask(id: task.id)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .scrollIndicators(.visible)

            Divider()
                .opacity(0.45)

            VStack(alignment: .leading, spacing: 12) {
                MetricRow(title: "Planned", value: "\(store.durationMinutes) min", icon: "clock")
                MetricRow(title: "Remaining", value: store.timeText, icon: "hourglass")
                MetricRow(title: "Sound", value: store.selectedSound.rawValue, icon: store.selectedSound.systemImage)
            }
        }
        .padding(22)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.white.opacity(0.16), lineWidth: 1)
        }
    }

}

private struct MetricRow: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        HStack {
            Label(title, systemImage: icon)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .font(.callout)
    }
}

private struct AddTaskButton: View {
    let size: CGFloat
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(.white.opacity(0.10))
            Image(systemName: "plus")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .frame(width: size, height: size)
        .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .opacity(isEnabled ? 1 : 0.45)
        .onTapGesture {
            guard isEnabled else { return }
            action()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Add")
        .accessibilityAddTraits(.isButton)
    }
}

private struct ChecklistRow: View {
    @Binding var task: FocusTask
    let delete: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button {
                task.isDone.toggle()
            } label: {
                HStack(spacing: 10) {
                    checkbox

                    Text(task.title)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .strikethrough(task.isDone, color: .secondary)
                    .foregroundStyle(task.isDone ? .secondary : .primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.86)
                    .truncationMode(.tail)

                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button(role: .destructive) {
                delete()
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(.white.opacity(0.06))
                    Image(systemName: "trash")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .frame(width: 28, height: 28)
                .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 10)
        .padding(.trailing, 8)
        .frame(height: 40)
        .background(.white.opacity(task.isDone ? 0.06 : 0.09), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var checkbox: some View {
        ZStack {
            if task.isDone {
                Image(systemName: task.isDone ? "checkmark" : "")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
        .frame(width: 24, height: 24)
        .background(task.isDone ? Color.accentColor : .white.opacity(0.10), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .stroke(.white.opacity(task.isDone ? 0 : 0.16), lineWidth: 1)
        }
    }
}
