import Foundation

enum AmbientSound: String, CaseIterable, Identifiable {
    case rain = "Rain"
    case cafe = "Cafe"
    case night = "Night"
    case silence = "Silence"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .rain: "cloud.rain"
        case .cafe: "cup.and.saucer"
        case .night: "moon.stars"
        case .silence: "speaker.slash"
        }
    }

    var subtitle: String {
        switch self {
        case .rain: "soft rainfall"
        case .cafe: "low room murmur"
        case .night: "quiet nocturne"
        case .silence: "timer only"
        }
    }
}

enum FocusSessionState {
    case idle
    case running
    case paused
    case completed
}

struct FocusTask: Identifiable, Equatable {
    let id = UUID()
    var title: String
    var isDone = false
}

struct FocusSummary: Equatable {
    var goal: String
    var minutesPlanned: Int
    var minutesFocused: Int
    var completedTasks: Int
    var totalTasks: Int
    var ambientSound: AmbientSound
    var endedAt: Date
}
