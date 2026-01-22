import SwiftUI
import Lottie

struct SplashView: View {
    @State private var isActive = false
    @Binding var isFinished: Bool
    
    var body: some View {
        VStack {
            if isActive {
                // Placeholder "animation" name - user needs to add a real file
                LottieView(animationName: "survey_splash", loopMode: .playOnce, contentMode: .scaleAspectFit) {
                    withAnimation(.easeOut(duration: 1.0)) {
                        isFinished = true
                    }
                }
                .frame(width: 300, height: 300)
            }
        }
        .onAppear {
            self.isActive = true
        }
    }
}
