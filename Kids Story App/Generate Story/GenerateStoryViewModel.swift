//
//  GenerateStoryViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-02.
//

import Foundation
import Combine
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

class GenerateStoryViewModel: ObservableObject {
    @Published var storyTitle: String = ""
    @Published var storyText: String = ""
    @Published var storyDescription: String = ""
    @Published var storyLanguage: String = ""
    @Published var storyId: String = ""
    @Published var isLoading: Bool = false
    let errorPublisher = PassthroughSubject<Error, Never>()
    
    private let apiService = APIService()
    private let db = Firestore.firestore()

    func sendStoryPromptToOpenAI(prompt: String, storyLanguage: String, storyDescription: String) {
        storyTitle = ""
        storyText = ""
        isLoading = true

        Task {
            do {
                let messages = [ChatRequest.Message(role: "user", content: prompt)]
                let response = try await apiService.sendMessage(messages: messages)
                
                if let content = response.choices.first?.message.content {
                    await MainActor.run {
                        isLoading = false
                        extractTitleAndStory(from: content)
                    }
                    try await saveStoryToFirestore(storyText: storyText, storyTitle: storyTitle, storyLanguage: storyLanguage, storyDescription: storyDescription)
                } else {
                    await MainActor.run {
                        isLoading = false
                    }
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorPublisher.send(error)
                }
            }
        }
    }

    private func extractTitleAndStory(from response: String) {
        let lines = response.components(separatedBy: "\n")
        if let titleLine = lines.first(where: { $0.starts(with: "Title:") }) {
            storyTitle = titleLine.replacingOccurrences(of: "Title:", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
        }
        storyText = lines.dropFirst().joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // MARK: - Save Story
    func saveStoryToFirestore(storyText: String, storyTitle: String, storyLanguage: String, storyDescription: String) async throws {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        let storyRef = db.collection("stories").document()
        let story = StoryModel(
                storyId: storyRef.documentID,
                userId: userId,
                created_date: Timestamp(),
                likes: 0,
                description: storyDescription,
                language: storyLanguage,
                title: storyTitle,
                text: storyText
            )
            
            // Convert StoryModel to a dictionary
            let storyData: [String: Any] = [
                "storyId": story.storyId,
                "userId": story.userId,
                "created_date": story.created_date,
                "likes": story.likes,
                "description": story.description,
                "language": story.language,
                "title": story.title,
                "text": story.text
            ]
        
        try await storyRef.setData(storyData)
        
        // Link story to user
        try await db.collection("users").document(userId).updateData([
            "storiesId": FieldValue.arrayUnion([story.storyId])
        ])
    }
}
