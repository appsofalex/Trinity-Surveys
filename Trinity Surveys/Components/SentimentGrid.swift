import SwiftUI

struct SentimentGrid: View {
    @Binding var selection: Int?
    var onSelection: (() -> Void)? = nil
    
    // 0: Sad, 1: Neutral, 2: Happy, 3: Excited
    let options = [
        (0, "😢", "Bad"),
        (1, "😐", "Fine"),
        (2, "🙂", "Good"),
        (3, "🤩", "Amazing")
    ]
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
            ForEach(options, id: \.0) { option in
                Button(action: {
                    withAnimation {
                        selection = option.0
                    }
                    let generator = UIImpactFeedbackGenerator(style: .medium)
                    generator.impactOccurred()
                    
                    if let onSelection = onSelection {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            onSelection()
                        }
                    }
                }) {
                    VStack {
                        Text(option.1)
                            .font(.system(size: 50))
                        Text(option.2)
                            .font(.headline)
                            .foregroundColor(Theme.primaryText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(selection == option.0 ? Theme.deepBlue.opacity(0.1) : Color.white)
                            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(selection == option.0 ? Theme.deepBlue : Color.gray.opacity(0.2), lineWidth: selection == option.0 ? 3 : 1)
                    )
                    .scaleEffect(selection == option.0 ? 1.05 : 1.0)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}
