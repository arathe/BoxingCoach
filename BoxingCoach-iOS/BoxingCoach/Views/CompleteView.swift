import SwiftUI

struct CompleteView: View {
    @EnvironmentObject var workoutManager: WorkoutManager

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Trophy
            VStack(spacing: 16) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.yellow)
                    .shadow(color: .yellow.opacity(0.5), radius: 20)

                Text("WORKOUT COMPLETE!")
                    .font(.system(size: 28, weight: .black))
                    .foregroundColor(.white)

                Text("Great work, champion!")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }

            // Stats
            VStack(spacing: 20) {
                HStack(spacing: 24) {
                    StatCard(
                        icon: "flag.checkered",
                        value: "\(workoutManager.currentRound)",
                        label: "Rounds"
                    )

                    StatCard(
                        icon: "clock.fill",
                        value: formatTime(workoutManager.totalElapsed),
                        label: "Active Time"
                    )

                    StatCard(
                        icon: "bolt.fill",
                        value: "\(workoutManager.totalCombosCompleted)",
                        label: "Combos"
                    )
                }
            }
            .padding()
            .background(Color.white.opacity(0.05))
            .cornerRadius(16)
            .padding(.horizontal, 24)

            Spacer()

            // New Workout Button
            Button(action: {
                workoutManager.newWorkout()
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("NEW WORKOUT")
                        .fontWeight(.bold)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.red, Color(red: 0.8, green: 0, blue: 0)]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(16)
                .shadow(color: .red.opacity(0.4), radius: 10, x: 0, y: 5)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }

    private func formatTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let secs = seconds % 60
        return String(format: "%d:%02d", minutes, secs)
    }
}

struct StatCard: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.red)

            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        CompleteView()
            .environmentObject(WorkoutManager())
    }
}
