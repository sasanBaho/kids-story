//
//  GenerateStoryViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-02.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

struct StoryModel: Codable, Identifiable {
    let storyId: String
    let userId: String
    let created_date: Timestamp
    let description: String
    let language: String
    var title: String
    let text: String
    var audioURL: String?
    
    var id: String {
        storyId
    }
}

@MainActor
class GenerateStoryViewModel: ObservableObject {
    @Published var storyTitle: String = ""
    @Published var storyText: String = ""
    @Published var storyLanguage: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var generatedStory: String?
    @Published var showReadingView: Bool = false
    @Published var selectedVoice: OpenAITTS.VoiceType = .alloy
    @Published var audioURL: String? = nil
    
    private let deepSeekService = DeepSeekService()
    
    func generateStory(prompt: String, storyLanguage: String) async {
        guard !prompt.isEmpty else {
            errorMessage = NSLocalizedString("please_enter_idea", comment: "")
            return
        }
        
        isLoading = true
        errorMessage = nil
        showReadingView = true
        
        do {
            // 1. Generate the story
            generatedStory = try await deepSeekService.generateStory(prompt: prompt)
            
            // 2. Extract title and story content
            if let story = generatedStory {
                extractTitleAndStory(from: story)
            }

        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func extractTitleAndStory(from response: String) {
        let lines = response.components(separatedBy: "\n")
        
        if let titleLine = lines.first(where: { $0.lowercased().contains("title:") }) {
            if let range = titleLine.range(of: "title:", options: .caseInsensitive) {
                var afterTitle = titleLine[range.upperBound...]
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                
                // Remove surrounding asterisks (e.g., "**", "*")
                afterTitle = afterTitle.trimmingCharacters(in: CharacterSet(charactersIn: "* "))
                
                storyTitle = afterTitle
            } else {
                storyTitle = "Untitled Story"
            }
        } else {
            storyTitle = lines.first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "Untitled Story"
        }

        // Drop the title line from the story body
        let bodyLines = lines.drop { $0.lowercased().contains("title:") }
        storyText = bodyLines
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private func logBlockedPrompt(_ prompt: String) {
        let db = Firestore.firestore()
        let logRef = db.collection("inappropriatePrompts").document()
        
        let data: [String: Any] = [
            "prompt": prompt,
            "timestamp": FieldValue.serverTimestamp()
        ]
        
        logRef.setData(data) { error in
            if let error = error {
                print("Failed to log blocked prompt: \(error.localizedDescription)")
            }
        }
    }
}
