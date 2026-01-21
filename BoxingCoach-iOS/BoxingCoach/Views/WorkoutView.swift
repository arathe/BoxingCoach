import SwiftUI

struct WorkoutView: View {
    @EnvironmentObject var workoutManager: WorkoutManager
    @State private var showQuitConfirmation = false

    var body: some View {
        VStack(spacing: 0) {
            // Top Bar
            HStack {
                // Round indicator
                if workoutManager.phase == .round || workoutManager.phase == .rest {
                    Text("ROUND \(workoutManager.currentRound) / \(workoutManager.totalRounds)")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                } else {
                    Text("GET READY")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }

                Spacer()

                // Quit button
                Button(action: {
                    showQuitConfirmation = true
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.gray)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)

            Spacer()

            // Timer Ring
            TimerRingView(
                progress: workoutManager.progress,
                timeString: workoutManager.formattedTime,
                phaseLabel: workoutManager.phaseLabel,
                phase: workoutManager.phase
            )
            .frame(width: 280, height: 280)

            Spacer()

            // Combo Display (during round)
            if workoutManager.phase == .round, let combo = workoutManager.currentCombo {
                ComboDisplayView(combo: combo, timeRemaining: workoutManager.comboTimeRemaining)
                    .transition(.opacity.combined(with: .scale))
            }

            // Rest Display
            if workoutManager.phase == .rest {
                RestDisplayView(nextCombo: workoutManager.nextCombo)
                    .transition(.opacity)
            }

            Spacer()

            // Pause Button
            Button(action: {
                workoutManager.togglePause()
            }) {
                Image(systemName: workoutManager.isPaused ? "play.fill" : "pause.fill")
                    .font(.title)
                    .foregroundColor(.white)
                    .frame(width: 70, height: 70)
                    .background(Circle().fill(Color.white.opacity(0.2)))
            }
            .padding(.bottom, 16)

            // Progress Bar
            VStack(spacing: 8) {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Background
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.1))

                        // Progress
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.red)
                            .frame(width: geometry.size.width * workoutManager.overallProgress)
                            .animation(.linear(duration: 0.5), value: workoutManager.overallProgress)
                    }
                }
                .frame(height: 8)

                Text("\(Int(workoutManager.overallProgress * 100))% Complete")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .alert("Quit Workout?", isPresented: $showQuitConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Quit", role: .destructive) {
                workoutManager.quitWorkout()
            }
        } message: {
            Text("Your progress will be lost.")
        }
    }
}

// MARK: - Combo Display

struct ComboDisplayView: View {
    let combo: Combo
    let timeRemaining: Int

    var body: some View {
        VStack(spacing: 16) {
            // Punch numbers
            HStack(spacing: 12) {
                ForEach(Array(combo.punches.enumerated()), id: \.offset) { index, punch in
                    Text("\(punch)")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 50, height: 50)
                        .background(Circle().fill(Color.red))
                        .scaleEffect(1.0)
                        .animation(
                            .spring(response: 0.3, dampingFraction: 0.6)
                                .delay(Double(index) * 0.1),
                            value: combo.id
                        )
                }
            }

            // Punch names
            Text(combo.punchNames)
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)

            // Time remaining for combo
            Text("\(timeRemaining)s")
                .font(.caption)
                .foregroundColor(.gray.opacity(0.7))
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
        .padding(.horizontal, 24)
    }
}

// MARK: - Rest Display

struct RestDisplayView: View {
    let nextCombo: Combo?

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "drop.fill")
                .font(.system(size: 40))
                .foregroundColor(.blue)
                .symbolEffect(.pulse)

            Text("Hydrate & Recover")
                .font(.headline)
                .foregroundColor(.white)

            if let next = nextCombo {
                VStack(spacing: 8) {
                    Text("NEXT UP")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.gray)
                        .tracking(2)

                    HStack(spacing: 8) {
                        ForEach(Array(next.punches.enumerated()), id: \.offset) { _, punch in
                            Text("\(punch)")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 32, height: 32)
                                .background(Circle().fill(Color.red.opacity(0.6)))
                        }
                    }

                    Text(next.punchNames)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
        .padding(.horizontal, 24)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        WorkoutView()
            .environmentObject(WorkoutManager())
    }
}
