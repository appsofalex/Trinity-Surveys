import Foundation
import SwiftData

class DataManager {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func saveResponse(_ response: SurveyResponse) {
        modelContext.insert(response)
        do {
            try modelContext.save()
            print("Survey response saved successfully.")
        } catch {
            print("Failed to save survey response: \(error)")
        }
    }
    
    func fetchAllResponses() -> [SurveyResponse] {
        do {
            let descriptor = FetchDescriptor<SurveyResponse>(sortBy: [SortDescriptor(\.timestamp, order: .reverse)])
            return try modelContext.fetch(descriptor)
        } catch {
            print("Failed to fetch responses: \(error)")
            return []
        }
    }
}
