import SwiftUI

struct Theme {
    static let aluminiumSilver = Color(red: 0.85, green: 0.85, blue: 0.87) // Approximate Aluminium
    static let deepBlue = Color.indigo // Using System Indigo as requested for Deep Blue
    static let background = Color.white
    
    // Text Colors
    static let primaryText = Color.black
    static let secondaryText = Color.gray
    static let buttonText = Color.white
    
    static let transitionDuration: Double = 0.5
}

extension View {
    func standardButtonStyle(isSelected: Bool = false) -> some View {
        self
            .padding()
            .background(isSelected ? Theme.deepBlue : Theme.aluminiumSilver)
            .foregroundColor(isSelected ? Theme.buttonText : Theme.primaryText)
            .cornerRadius(10)
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
    }
}
