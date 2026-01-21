import SwiftUI

struct ContentView: View {
    @StateObject private var workoutManager = WorkoutManager()

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.black, Color(red: 0.15, green: 0.0, blue: 0.0)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Content based on phase
            switch workoutManager.phase {
            case .setup:
                SetupView()
                    .environmentObject(workoutManager)
                    .transition(.opacity)

            case .getReady, .round, .rest:
                WorkoutView()
                    .environmentObject(workoutManager)
                    .transition(.opacity)

            case .complete:
                CompleteView()
                    .environmentObject(workoutManager)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: workoutManager.phase == .setup)
        .animation(.easeInOut(duration: 0.3), value: workoutManager.phase == .complete)
    }
}

#Preview {
    ContentView()
}
