import Foundation
import SwiftUI
import UIKit

class WorkoutManager: ObservableObject {
    // MARK: - Constants
    private let roundDuration = 180 // 3 minutes per round
    private let comboDuration = 30 // 30 seconds per combo (was missing, needed for combo timing)
    private let getReadyDuration = 10

    // MARK: - Published Properties
    @Published var phase: WorkoutPhase = .setup
    @Published var selectedDuration: Int = 30
    @Published var selectedIntensity: Intensity = .intermediate

    @Published var workout: Workout?
    @Published var currentRound: Int = 0
    @Published var currentComboIndex: Int = 0

    @Published var timeRemaining: Int = 0
    @Published var comboTimeRemaining: Int = 30
    @Published var totalElapsed: Int = 0
    @Published var totalCombosCompleted: Int = 0

    @Published var isPaused: Bool = false

    // MARK: - Private Properties
    private var timer: Timer?
    private var lastTickTime: Date?
    private var audioManager = AudioManager.shared

    // MARK: - Computed Properties
    var currentCombo: Combo? {
        guard let workout = workout,
              currentRound > 0,
              currentRound <= workout.rounds.count else { return nil }

        let round = workout.rounds[currentRound - 1]
        guard currentComboIndex < round.combos.count else { return nil }

        return round.combos[currentComboIndex]
    }

    var nextCombo: Combo? {
        guard let workout = workout,
              currentRound > 0,
              currentRound <= workout.rounds.count else { return nil }

        let round = workout.rounds[currentRound - 1]
        let nextIndex = currentComboIndex + 1

        if nextIndex < round.combos.count {
            return round.combos[nextIndex]
        } else if currentRound < workout.totalRounds {
            // Get first combo of next round
            return workout.rounds[currentRound].combos.first
        }

        return nil
    }

    var totalRounds: Int {
        workout?.totalRounds ?? 0
    }

    var estimatedRounds: Int {
        let restPeriod = selectedIntensity.restDuration
        return Int((Double(selectedDuration) * 60 + Double(restPeriod)) / Double(roundDuration + restPeriod))
    }

    var phaseMaxTime: Int {
        switch phase {
        case .getReady:
            return getReadyDuration
        case .round:
            return roundDuration
        case .rest:
            return selectedIntensity.restDuration
        default:
            return 0
        }
    }

    var progress: Double {
        guard phaseMaxTime > 0 else { return 0 }
        return Double(phaseMaxTime - timeRemaining) / Double(phaseMaxTime)
    }

    var overallProgress: Double {
        guard let workout = workout else { return 0 }

        let totalWorkoutTime = calculateTotalWorkoutTime()
        guard totalWorkoutTime > 0 else { return 0 }

        return min(1.0, Double(totalElapsed) / Double(totalWorkoutTime))
    }

    var formattedTime: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var phaseLabel: String {
        switch phase {
        case .setup: return ""
        case .getReady: return "GET READY"
        case .round: return "ROUND"
        case .rest: return "REST"
        case .complete: return "COMPLETE"
        }
    }

    // MARK: - Workout Generation

    func generateWorkout() {
        let restPeriod = selectedIntensity.restDuration
        let totalRounds = Int((Double(selectedDuration) * 60 + Double(restPeriod)) / Double(roundDuration + restPeriod))
        let combosPerRound = roundDuration / comboDuration

        let availableCombos = CombinationsData.combos(for: selectedIntensity)
        var rounds: [Round] = []

        for roundNum in 1...totalRounds {
            var roundCombos: [Combo] = []
            var usedIndices = Set<Int>()

            // Progressive difficulty: bias toward harder combos in last 30%
            let isHardPhase = Double(roundNum) / Double(totalRounds) > 0.7

            for _ in 0..<combosPerRound {
                var selectedCombo: Combo

                if isHardPhase && selectedIntensity != .beginner {
                    // Prefer harder combos
                    let advancedStart = selectedIntensity == .advanced ?
                        CombinationsData.beginner.count + CombinationsData.intermediate.count :
                        CombinationsData.beginner.count

                    var index: Int
                    var attempts = 0
                    repeat {
                        if attempts < 5 {
                            index = Int.random(in: advancedStart..<availableCombos.count)
                        } else {
                            index = Int.random(in: 0..<availableCombos.count)
                        }
                        attempts += 1
                    } while usedIndices.contains(index) && usedIndices.count < availableCombos.count

                    usedIndices.insert(index)
                    selectedCombo = availableCombos[index]
                } else {
                    var index: Int
                    repeat {
                        index = Int.random(in: 0..<availableCombos.count)
                    } while usedIndices.contains(index) && usedIndices.count < availableCombos.count

                    usedIndices.insert(index)
                    selectedCombo = availableCombos[index]
                }

                var combo = selectedCombo
                combo.duration = comboDuration
                roundCombos.append(combo)
            }

            let restAfter = roundNum < totalRounds ? restPeriod : 0
            rounds.append(Round(roundNumber: roundNum, combos: roundCombos, restAfter: restAfter))
        }

        workout = Workout(
            rounds: rounds,
            totalRounds: totalRounds,
            intensity: selectedIntensity,
            duration: selectedDuration
        )
    }

    private func calculateTotalWorkoutTime() -> Int {
        guard let workout = workout else { return 0 }

        var total = 0
        for round in workout.rounds {
            total += roundDuration
            total += round.restAfter
        }
        return total
    }

    // MARK: - Workout Control

    func startWorkout() {
        generateWorkout()
        currentRound = 0
        currentComboIndex = 0
        totalElapsed = 0
        totalCombosCompleted = 0
        isPaused = false

        // Keep screen awake
        UIApplication.shared.isIdleTimerDisabled = true

        // Start with get ready phase
        startGetReadyPhase()
    }

    func togglePause() {
        isPaused.toggle()

        if isPaused {
            stopTimer()
        } else {
            startTimer()
        }
    }

    func quitWorkout() {
        stopTimer()
        phase = .setup
        workout = nil
        UIApplication.shared.isIdleTimerDisabled = false
    }

    func newWorkout() {
        phase = .setup
        workout = nil
        currentRound = 0
        totalElapsed = 0
        totalCombosCompleted = 0
    }

    // MARK: - Phase Management

    private func startGetReadyPhase() {
        phase = .getReady
        timeRemaining = getReadyDuration
        audioManager.playGetReady()
        startTimer()
    }

    private func startRoundPhase() {
        currentRound += 1
        currentComboIndex = 0
        phase = .round
        timeRemaining = roundDuration
        comboTimeRemaining = comboDuration
        audioManager.playRoundStart()
    }

    private func startRestPhase() {
        phase = .rest
        timeRemaining = selectedIntensity.restDuration
        audioManager.playRoundEnd()
    }

    private func completeWorkout() {
        stopTimer()
        phase = .complete
        audioManager.playWorkoutComplete()
        UIApplication.shared.isIdleTimerDisabled = false
    }

    // MARK: - Timer Management

    private func startTimer() {
        lastTickTime = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        guard !isPaused else { return }

        let now = Date()
        guard let lastTick = lastTickTime else {
            lastTickTime = now
            return
        }

        let delta = now.timeIntervalSince(lastTick)
        lastTickTime = now

        // Only decrement when at least 1 second has passed
        if delta >= 0.1 {
            // Handle countdown audio
            if timeRemaining <= 3 && timeRemaining > 0 {
                let newTime = timeRemaining - (delta >= 1.0 ? 1 : 0)
                if newTime < timeRemaining && newTime >= 0 {
                    audioManager.playCountdown()
                }
            }

            // Decrement time (accumulate small deltas)
            if delta >= 1.0 {
                timeRemaining -= 1

                if phase == .round {
                    totalElapsed += 1
                    comboTimeRemaining -= 1

                    // Check for combo change
                    if comboTimeRemaining <= 0 {
                        totalCombosCompleted += 1
                        currentComboIndex += 1

                        if let workout = workout,
                           currentRound > 0,
                           currentRound <= workout.rounds.count {
                            let round = workout.rounds[currentRound - 1]
                            if currentComboIndex < round.combos.count {
                                comboTimeRemaining = comboDuration
                                audioManager.playComboChange()
                            }
                        }
                    }
                }

                // Check for phase transition
                if timeRemaining <= 0 {
                    transitionPhase()
                }

                // Reset lastTickTime to track the next second
                lastTickTime = now
            }
        }
    }

    private func transitionPhase() {
        switch phase {
        case .getReady:
            startRoundPhase()

        case .round:
            totalCombosCompleted += 1 // Count the last combo
            if let workout = workout, currentRound < workout.totalRounds {
                startRestPhase()
            } else {
                completeWorkout()
            }

        case .rest:
            startRoundPhase()

        default:
            break
        }
    }
}
