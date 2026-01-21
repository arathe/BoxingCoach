import SwiftUI

struct TimerRingView: View {
    let progress: Double
    let timeString: String
    let phaseLabel: String
    let phase: WorkoutPhase

    private let lineWidth: CGFloat = 12

    var ringColor: Color {
        switch phase {
        case .getReady:
            return .orange
        case .round:
            return .red
        case .rest:
            return .green
        default:
            return .gray
        }
    }

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: lineWidth)

            // Progress ring
            Circle()
                .trim(from: 0, to: CGFloat(min(progress, 1.0)))
                .stroke(
                    ringColor,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.1), value: progress)

            // Center content
            VStack(spacing: 8) {
                Text(phaseLabel)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(ringColor)
                    .tracking(2)

                Text(timeString)
                    .font(.system(size: 56, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }
        }
        .padding(20)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()

        TimerRingView(
            progress: 0.65,
            timeString: "2:35",
            phaseLabel: "ROUND",
            phase: .round
        )
        .frame(width: 280, height: 280)
    }
}
