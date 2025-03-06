//
//  GenerateStoryViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-02.
//

import Foundation
import Combine

class GenerateStoryViewModel: ObservableObject {
    @Published var storyText: String = ""
    @Published var isLoading: Bool = false
    private let apiService = APIService()
    let errorPublisher = PassthroughSubject<Error, Never>()

    func sendMessage(userMessage: String) {
        storyText = "" // Clear previous response
        isLoading = true

        Task {
            do {
                let messages = [ChatRequest.Message(role: "user", content: userMessage)] // Only the current prompt
                let response = try await apiService.sendMessage(messages: messages)
                await MainActor.run {
                    isLoading = false
                    if let content = response.choices.first?.message.content {
                        storyText = content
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
}
