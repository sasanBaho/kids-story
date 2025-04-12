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
    let likes: Int
    let description: String
    let language: String
    var title: String
    let text: String
    
    var id: String {
        storyId
    }
}

@MainActor
class GenerateStoryViewModel: ObservableObject {
    @Published var storyTitle: String = ""
    @Published var storyText: String = ""
    @Published var storyDescription: String = ""
    @Published var storyLanguage: String = ""
    @Published var storyId: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var generatedStory: String?
    @Published var showReadingView: Bool = false
    @Published var selectedVoice: OpenAITTS.VoiceType = .nova
    
    private let deepSeekService = DeepSeekService()
    private let db = Firestore.firestore()
    
    func generateStory(prompt: String, storyLanguage: String, storyDescription: String) async {
        guard !prompt.isEmpty else {
            errorMessage = "Please enter a story idea"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            // 1. Generate the story
            generatedStory = try await deepSeekService.generateStory(prompt: prompt)
            
            // 2. Extract title and story content
            if let story = generatedStory {
                extractTitleAndStory(from: story)
            }
            
            // 3. Save to Firestore
            try await saveStoryToFirestore(
                storyText: storyText,
                storyTitle: storyTitle,
                storyLanguage: storyLanguage,
                storyDescription: storyDescription
            )
            
            // 4. Show reading view
            showReadingView = true
            
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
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


    
    private func saveStoryToFirestore(
        storyText: String,
        storyTitle: String,
        storyLanguage: String,
        storyDescription: String
    ) async throws {
        guard let userId = Auth.auth().currentUser?.uid else {
            throw NSError(domain: "Auth", code: 0, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        let storyRef = db.collection("stories").document()
        storyId = storyRef.documentID
        
        let story = StoryModel(
            storyId: storyId,
            userId: userId,
            created_date: Timestamp(),
            likes: 0,
            description: storyDescription,
            language: storyLanguage,
            title: storyTitle,  // Now properly extracted
            text: storyText
        )
        
        try await storyRef.setData([
            "storyId": story.storyId,
            "userId": story.userId,
            "created_date": story.created_date,
            "likes": story.likes,
            "description": story.description,
            "language": story.language,
            "title": story.title,
            "text": story.text
        ])
        
        // Link story to user
        try await db.collection("users").document(userId).updateData([
            "storiesId": FieldValue.arrayUnion([story.storyId])
        ])
    }
}
