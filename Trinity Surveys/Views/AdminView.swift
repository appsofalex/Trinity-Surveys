import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct AdminView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \SurveyResponse.timestamp, order: .reverse) private var responses: [SurveyResponse]
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(responses) { response in
                    VStack(alignment: .leading) {
                        HStack {
                            Text(response.timestamp.formatted(date: .numeric, time: .shortened))
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer()
                            if response.durabilityRating {
                                Image(systemName: "arrow.triangle.2.circlepath")
                                    .foregroundColor(.green)
                            }
                        }
                        
                        Text("Quality: \(response.cupQuality)/5 | Exp: \(mapExperience(response.eventExperience))")
                            .font(.subheadline)
                        
                        if !response.additionalComments.isEmpty {
                            Text(response.additionalComments)
                                .font(.caption)
                                .italic()
                                .lineLimit(2)
                        }
                    }
                }
            }
            .navigationTitle("Survey Responses")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    ShareLink(item: generateCSV()) {
                        Label("Export CSV", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
    }
    
    private func mapExperience(_ value: Int) -> String {
        switch value {
        case 0: return "Sad"
        case 1: return "Neutral"
        case 2: return "Happy"
        case 3: return "Excited"
        default: return "Unknown"
        }
    }
    
    private func generateCSV() -> URL {
        var csvString = "ID,Timestamp,Cup Quality,Event Experience,Drink Taste,Durability (Reuse),Additional Comments\n"
        
        for response in responses {
            let id = response.id.uuidString
            let timestamp = response.timestamp.ISO8601Format()
            let quality = String(response.cupQuality)
            let experience = mapExperience(response.eventExperience)
            let taste = response.drinkTaste
            let reuse = response.durabilityRating ? "Yes" : "No"
            // Escape quotes and newlines in comments
            let comments = "\"" + response.additionalComments.replacingOccurrences(of: "\"", with: "\"\"") + "\""
            
            let line = "\(id),\(timestamp),\(quality),\(experience),\(taste),\(reuse),\(comments)\n"
            csvString.append(line)
        }
        
        let fileName = "SurveyExport-\(Date().ISO8601Format()).csv"
        let path = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        do {
            try csvString.write(to: path, atomically: true, encoding: .utf8)
            return path
        } catch {
            print("Error creating CSV: \(error)")
            return FileManager.default.temporaryDirectory // Fallback, though ideally handle error
        }
    }
}
