//
//  GenerateStoryViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-02.
//

import Foundation
import Combine

class GenerateStoryViewModel: ObservableObject {
    @Published var storyTitle: String = ""
    @Published var storyText: String = ""
    @Published var isLoading: Bool = false
    private let apiService = APIService()
    let errorPublisher = PassthroughSubject<Error, Never>()

    func sendMessage(userMessage: String) {
        storyTitle = ""
        storyText = "" // Clear previous response
        isLoading = true

        Task {
            do {
                let messages = [ChatRequest.Message(role: "user", content: userMessage)] // Only the current prompt
                let response = try await apiService.sendMessage(messages: messages)
                await MainActor.run {
                    isLoading = false
                    if let content = response.choices.first?.message.content {
                        extractTitleAndStory(from: content)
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
}
