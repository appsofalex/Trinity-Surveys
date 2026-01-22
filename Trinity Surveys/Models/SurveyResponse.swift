import Foundation
import SwiftData

@Model
class SurveyResponse {
    var id: UUID
    var timestamp: Date
    var cupQuality: Int // 1-5
    var eventExperience: Int // 0: Sad, 1: Neutral, 2: Happy, 3: Excited (mapped in UI)
    var drinkTaste: String // "Better", "No difference", "Worse"
    var durabilityRating: Bool // True = Yes, False = No (mapped from toggle)
    var additionalComments: String
    
    init(id: UUID = UUID(),
         timestamp: Date = Date(),
         cupQuality: Int = 0,
         eventExperience: Int = 0,
         drinkTaste: String = "No difference",
         durabilityRating: Bool = false,
         additionalComments: String = "") {
        self.id = id
        self.timestamp = timestamp
        self.cupQuality = cupQuality
        self.eventExperience = eventExperience
        self.drinkTaste = drinkTaste
        self.durabilityRating = durabilityRating
        self.additionalComments = additionalComments
    }
}
