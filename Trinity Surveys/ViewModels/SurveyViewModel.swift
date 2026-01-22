import Foundation
import SwiftUI
import SwiftData
import Combine

@MainActor
class SurveyViewModel: ObservableObject {
    @Published var currentStep: Int = 0
    @Published var cupQuality: Int = 0
    @Published var eventExperience: Int? = nil // Optional to track selection
    @Published var drinkTaste: String = "No difference"
    @Published var durabilityRating: Bool = false
    @Published var additionalComments: String = ""
    @Published var isSurveyComplete: Bool = false
    
    // Track transitions direction
    @Published var isMovingForward: Bool = true
    
    let totalSteps = 5
    
    private var dataManager: DataManager?
    
    func setModelContext(_ context: ModelContext) {
        self.dataManager = DataManager(modelContext: context)
    }
    
    func nextStep() {
        if currentStep < totalSteps - 1 {
            isMovingForward = true
            withAnimation {
                currentStep += 1
            }
        } else {
            submitSurvey()
        }
    }
    
    func previousStep() {
        if currentStep > 0 {
            isMovingForward = false
            withAnimation {
                currentStep -= 1
            }
        }
    }
    
    func submitSurvey() {
        let response = SurveyResponse(
            cupQuality: cupQuality,
            eventExperience: eventExperience ?? 1, // Default to Neutral if somehow nil, but UI should prevent
            drinkTaste: drinkTaste,
            durabilityRating: durabilityRating,
            additionalComments: additionalComments
        )
        
        dataManager?.saveResponse(response)
        
        withAnimation {
            isSurveyComplete = true
        }
    }
    
    func resetSurvey() {
        // Reset state for new survey
        isMovingForward = true
        currentStep = 0
        cupQuality = 0
        eventExperience = nil
        drinkTaste = "No difference"
        durabilityRating = false
        additionalComments = ""
        isSurveyComplete = false
    }
    
    // Helper to determine if we can proceed
    var canProceed: Bool {
        switch currentStep {
        case 0: return cupQuality > 0
        case 1: return eventExperience != nil
        case 2: return true // Picker always has value
        case 3: return true // Toggle always has value
        case 4: return true // Text editor can be empty
        default: return false
        }
    }
    
    var progress: Double {
        return Double(currentStep + 1) / Double(totalSteps)
    }
}
