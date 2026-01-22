import SwiftUI

struct StarRatingView: View {
    @Binding var rating: Int
    var maxRating: Int = 5
    var onSelection: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            ForEach(1...maxRating, id: \.self) { number in
                Image(systemName: number <= rating ? "star.fill" : "star")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 44, height: 44) // Good tap target
                    .foregroundColor(number <= rating ? .yellow : Color.gray.opacity(0.3)) // Lighter gray for unselected
                    .background(
                        Circle()
                            .fill(Theme.background) // Ensure contrast against background
                            .shadow(color: .black.opacity(0.1), radius: 2)
                    )
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            rating = number
                        }
                        let generator = UIImpactFeedbackGenerator(style: .medium)
                        generator.impactOccurred()
                        
                        // Delay slighty to let animation play
                        if let onSelection = onSelection {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                onSelection()
                            }
                        }
                    }
            }
        }
        .padding()
    }
}
