import Foundation
import Observation

@Observable
@MainActor
final class FocusStore {
    var goal = ""
    var durationMinutes = 25
    var remainingSeconds = 25 * 60
    var selectedSound: AmbientSound = .rain {
        didSet {
            guard isRunning else { return }
            ambientSoundService.play(selectedSound)
        }
    }
    var tasks: [FocusTask] = [
        FocusTask(title: "Open the working file"),
        FocusTask(title: "Finish the first small step")
    ]
    var newTaskTitle = ""
    var sessionState: FocusSessionState = .idle
    var lastSummary: FocusSummary?

    private var timer: Timer?
    private var startedAt: Date?
    private let ambientSoundService = AmbientSoundService()
    private let maxTaskCount = 12

    var canStart: Bool {
        !goal.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && sessionState != .running
    }

    var isRunning: Bool {
        sessionState == .running
    }

    var progress: Double {
        let total = max(durationMinutes * 60, 1)
        return 1 - Double(remainingSeconds) / Double(total)
    }

    var timeText: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return "\(minutes):\(String(format: "%02d", seconds))"
    }

    var completedTaskCount: Int {
        tasks.filter(\.isDone).count
    }

    var canAddTask: Bool {
        !newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && tasks.count < maxTaskCount
    }

    func start() {
        guard canStart else { return }
        lastSummary = nil
        remainingSeconds = durationMinutes * 60
        startedAt = Date()
        sessionState = .running
        ambientSoundService.play(selectedSound)
        scheduleTimer()
    }

    func togglePause() {
        switch sessionState {
        case .running:
            sessionState = .paused
            timer?.invalidate()
            ambientSoundService.stop()
        case .paused:
            sessionState = .running
            ambientSoundService.play(selectedSound)
            scheduleTimer()
        case .idle, .completed:
            break
        }
    }

    func finish() {
        guard sessionState != .idle else { return }
        completeSession()
    }

    func reset() {
        timer?.invalidate()
        ambientSoundService.stop()
        sessionState = .idle
        remainingSeconds = durationMinutes * 60
        startedAt = nil
        lastSummary = nil
    }

    func updateDuration(_ minutes: Int) {
        durationMinutes = minutes
        if sessionState == .idle || sessionState == .completed {
            remainingSeconds = minutes * 60
        }
    }

    func addTask() {
        let title = newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty, tasks.count < maxTaskCount else { return }
        tasks.append(FocusTask(title: title))
        newTaskTitle = ""
    }

    func removeTasks(at offsets: IndexSet) {
        tasks.remove(atOffsets: offsets)
    }

    func removeTask(id: FocusTask.ID) {
        tasks.removeAll { $0.id == id }
    }

    private func scheduleTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    private func tick() {
        guard sessionState == .running else { return }
        if remainingSeconds > 0 {
            remainingSeconds -= 1
        }
        if remainingSeconds == 0 {
            completeSession()
        }
    }

    private func completeSession() {
        timer?.invalidate()
        ambientSoundService.stop()
        let focusedSeconds = startedAt.map { max(0, Int(Date().timeIntervalSince($0))) } ?? (durationMinutes * 60 - remainingSeconds)
        lastSummary = FocusSummary(
            goal: goal,
            minutesPlanned: durationMinutes,
            minutesFocused: max(1, focusedSeconds / 60),
            completedTasks: completedTaskCount,
            totalTasks: tasks.count,
            ambientSound: selectedSound,
            endedAt: Date()
        )
        sessionState = .completed
    }
}
