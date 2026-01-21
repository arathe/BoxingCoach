import Foundation

// MARK: - Enums

enum Intensity: String, CaseIterable, Identifiable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"

    var id: String { rawValue }

    var restDuration: Int {
        switch self {
        case .beginner: return 90
        case .intermediate: return 60
        case .advanced: return 45
        }
    }

    var fireEmoji: String {
        switch self {
        case .beginner: return "1"
        case .intermediate: return "2"
        case .advanced: return "3"
        }
    }
}

enum WorkoutPhase {
    case setup
    case getReady
    case round
    case rest
    case complete
}

// MARK: - Punch

enum Punch: Int, CaseIterable {
    case jab = 1
    case cross = 2
    case leadHook = 3
    case rearHook = 4
    case leadUppercut = 5
    case rearUppercut = 6

    var name: String {
        switch self {
        case .jab: return "Jab"
        case .cross: return "Cross"
        case .leadHook: return "Lead Hook"
        case .rearHook: return "Rear Hook"
        case .leadUppercut: return "Lead Uppercut"
        case .rearUppercut: return "Rear Uppercut"
        }
    }
}

// MARK: - Combo

struct Combo: Identifiable {
    let id = UUID()
    let punches: [Int]
    let name: String
    let focus: String
    var duration: Int = 30

    var punchNames: String {
        punches.compactMap { Punch(rawValue: $0)?.name }.joined(separator: " - ")
    }
}

// MARK: - Round

struct Round: Identifiable {
    let id = UUID()
    let roundNumber: Int
    var combos: [Combo]
    let restAfter: Int
}

// MARK: - Workout

struct Workout {
    var rounds: [Round]
    let totalRounds: Int
    let intensity: Intensity
    let duration: Int
}

// MARK: - Combinations Data

struct CombinationsData {
    static let beginner: [Combo] = [
        Combo(punches: [1, 1], name: "Double Jab", focus: "speed"),
        Combo(punches: [1, 2], name: "Jab-Cross", focus: "power"),
        Combo(punches: [1, 1, 2], name: "Jab-Jab-Cross", focus: "rhythm"),
        Combo(punches: [1, 2, 1], name: "Jab-Cross-Jab", focus: "speed"),
        Combo(punches: [1, 2, 1, 2], name: "Jab-Cross-Jab-Cross", focus: "endurance"),
        Combo(punches: [2, 1, 2], name: "Cross-Jab-Cross", focus: "power")
    ]

    static let intermediate: [Combo] = [
        Combo(punches: [1, 2, 3], name: "Jab-Cross-Hook", focus: "power"),
        Combo(punches: [1, 2, 3, 2], name: "Jab-Cross-Hook-Cross", focus: "combination"),
        Combo(punches: [3, 2, 3], name: "Hook-Cross-Hook", focus: "power"),
        Combo(punches: [1, 1, 2, 3], name: "Jab-Jab-Cross-Hook", focus: "rhythm"),
        Combo(punches: [1, 2, 1, 2, 3], name: "Jab-Cross-Jab-Cross-Hook", focus: "endurance"),
        Combo(punches: [3, 4], name: "Lead Hook-Rear Hook", focus: "power"),
        Combo(punches: [1, 2, 3, 4], name: "Jab-Cross-Lead Hook-Rear Hook", focus: "combination"),
        Combo(punches: [2, 3, 2], name: "Cross-Hook-Cross", focus: "power"),
        Combo(punches: [1, 3, 2], name: "Jab-Hook-Cross", focus: "timing")
    ]

    static let advanced: [Combo] = [
        Combo(punches: [1, 2, 5, 2], name: "Jab-Cross-Uppercut-Cross", focus: "combination"),
        Combo(punches: [1, 2, 3, 6], name: "Jab-Cross-Hook-Uppercut", focus: "variety"),
        Combo(punches: [5, 2, 3, 2], name: "Uppercut-Cross-Hook-Cross", focus: "power"),
        Combo(punches: [1, 6, 3, 2], name: "Jab-Uppercut-Hook-Cross", focus: "timing"),
        Combo(punches: [1, 2, 5, 6, 3], name: "Jab-Cross-Lead Upper-Rear Upper-Hook", focus: "advanced"),
        Combo(punches: [3, 6, 3, 2], name: "Hook-Uppercut-Hook-Cross", focus: "power"),
        Combo(punches: [1, 1, 2, 3, 6, 2], name: "Jab-Jab-Cross-Hook-Uppercut-Cross", focus: "endurance"),
        Combo(punches: [5, 6], name: "Lead Uppercut-Rear Uppercut", focus: "power"),
        Combo(punches: [2, 5, 2, 3], name: "Cross-Uppercut-Cross-Hook", focus: "combination"),
        Combo(punches: [1, 2, 3, 2, 5, 6], name: "Full Combination", focus: "advanced")
    ]

    static func combos(for intensity: Intensity) -> [Combo] {
        switch intensity {
        case .beginner:
            return beginner
        case .intermediate:
            return beginner + intermediate
        case .advanced:
            return beginner + intermediate + advanced
        }
    }
}

// MARK: - Duration Options

struct DurationOption: Identifiable {
    let id = UUID()
    let minutes: Int

    var display: String {
        "\(minutes)"
    }
}

let durationOptions: [DurationOption] = [
    DurationOption(minutes: 15),
    DurationOption(minutes: 30),
    DurationOption(minutes: 45),
    DurationOption(minutes: 60)
]
