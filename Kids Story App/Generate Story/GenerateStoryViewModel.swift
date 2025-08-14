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
    
    private let openAIService = OpenAIService()
    private let db = Firestore.firestore()
    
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
            generatedStory = try await openAIService.generateStory(prompt: prompt)
            
            // 2. Extract title and story content
            if let story = generatedStory {
                extractTitleAndStory(from: story)
            }
            
            try await countUserGeneratedStory()

        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func extractTitleAndStory(from response: String) {
        let lines = response
            .components(separatedBy: .newlines)
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty } // remove empty lines
        
        if let firstLine = lines.first {
            // Remove any leading/trailing brackets from the title
            storyTitle = firstLine
                .trimmingCharacters(in: CharacterSet(charactersIn: "[]"))
                .trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            storyTitle = "Untitled Story"
        }

        // Remove the first line (title) from the story text
        let bodyLines = lines.dropFirst()
        storyText = bodyLines
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    
    func userSubscriptionLogToFirebase(isSubscribed: Bool) async throws {
        // 1. Get current user
        let user = try AuthenticationManager.shared.getAuthenticatedUser()
        let userDocRef = db.collection("users").document(user.uid)

        // 2. Atomically increment the audioPlayedCount field by 1
        try await userDocRef.updateData([
            "isSubscribed": isSubscribed
        ])
    }
    
    func countUserGeneratedStory() async throws {
        // 1. Get current user
        let user = try AuthenticationManager.shared.getAuthenticatedUser()
        let userDocRef = db.collection("users").document(user.uid)

        // 2. Atomically increment the audioPlayedCount field by 1
        try await userDocRef.updateData([
            "storyGeneratedCount": FieldValue.increment(Int64(1))
        ])
    }

}
