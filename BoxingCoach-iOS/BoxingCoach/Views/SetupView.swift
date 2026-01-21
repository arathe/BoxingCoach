import SwiftUI

struct SetupView: View {
    @EnvironmentObject var workoutManager: WorkoutManager

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "figure.boxing")
                        .font(.system(size: 60))
                        .foregroundColor(.red)

                    Text("BOXING COACH")
                        .font(.system(size: 32, weight: .black))
                        .foregroundColor(.white)

                    Text("Train like a champion")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.top, 40)

                // Duration Selection
                VStack(spacing: 16) {
                    Text("WORKOUT DURATION")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.gray)
                        .tracking(2)

                    HStack(spacing: 12) {
                        ForEach(durationOptions) { option in
                            DurationButton(
                                minutes: option.minutes,
                                isSelected: workoutManager.selectedDuration == option.minutes
                            ) {
                                workoutManager.selectedDuration = option.minutes
                            }
                        }
                    }
                }

                // Intensity Selection
                VStack(spacing: 16) {
                    Text("INTENSITY LEVEL")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.gray)
                        .tracking(2)

                    HStack(spacing: 12) {
                        ForEach(Intensity.allCases) { intensity in
                            IntensityButton(
                                intensity: intensity,
                                isSelected: workoutManager.selectedIntensity == intensity
                            ) {
                                workoutManager.selectedIntensity = intensity
                            }
                        }
                    }
                }

                // Workout Preview
                VStack(spacing: 12) {
                    Text("WORKOUT PREVIEW")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.gray)
                        .tracking(2)

                    HStack(spacing: 24) {
                        PreviewStat(value: "\(workoutManager.estimatedRounds)", label: "Rounds")
                        PreviewStat(value: "3:00", label: "Round")
                        PreviewStat(value: formatRestTime(workoutManager.selectedIntensity.restDuration), label: "Rest")
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(12)
                }

                // Punch Reference
                VStack(spacing: 16) {
                    Text("PUNCH REFERENCE")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.gray)
                        .tracking(2)

                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        ForEach(Punch.allCases, id: \.rawValue) { punch in
                            PunchReferenceCard(punch: punch)
                        }
                    }
                }
                .padding(.horizontal)

                // Start Button
                Button(action: {
                    workoutManager.startWorkout()
                }) {
                    Text("START WORKOUT")
                        .font(.headline)
                        .fontWeight(.bold)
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
            .padding(.horizontal)
        }
    }

    private func formatRestTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let secs = seconds % 60
        return String(format: "%d:%02d", minutes, secs)
    }
}

// MARK: - Supporting Views

struct DurationButton: View {
    let minutes: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text("\(minutes)")
                    .font(.system(size: 24, weight: .bold))
                Text("min")
                    .font(.caption2)
            }
            .foregroundColor(isSelected ? .white : .gray)
            .frame(width: 70, height: 70)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.red : Color.white.opacity(0.1))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.red : Color.clear, lineWidth: 2)
            )
        }
    }
}

struct IntensityButton: View {
    let intensity: Intensity
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                HStack(spacing: 2) {
                    ForEach(0..<Int(intensity.fireEmoji)!, id: \.self) { _ in
                        Image(systemName: "flame.fill")
                            .font(.caption)
                    }
                }
                .foregroundColor(isSelected ? .orange : .gray)

                Text(intensity.rawValue)
                    .font(.caption)
                    .fontWeight(.semibold)
            }
            .foregroundColor(isSelected ? .white : .gray)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.red.opacity(0.8) : Color.white.opacity(0.1))
            )
        }
    }
}

struct PreviewStat: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}

struct PunchReferenceCard: View {
    let punch: Punch

    var body: some View {
        HStack(spacing: 8) {
            Text("\(punch.rawValue)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(Circle().fill(Color.red))

            Text(punch.name)
                .font(.caption)
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.05))
        .cornerRadius(8)
    }
}

#Preview {
    SetupView()
        .environmentObject(WorkoutManager())
        .preferredColorScheme(.dark)
}
