import SwiftUI

struct ContentView: View {
    @State private var isSplashFinished = false
    
    var body: some View {
        ZStack {
            if !isSplashFinished {
                SplashView(isFinished: $isSplashFinished)
                    .transition(.opacity)
                    .zIndex(1) // Ensure it stays on top during transition
            } else {
                SurveyView()
                    .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 1.0), value: isSplashFinished)
    }
}

#Preview {
    ContentView()
}
