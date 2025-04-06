//
//  DeepSeekService.swift
//  test-deepseek
//
//  Created by Sasan Baho on 2025-04-05.
//

import Foundation

class DeepSeekService {
    private let apiKey = "sk-6171f014249e4ee997b3fc5c07a99a89" // Replace with your actual API key
    private let baseURL = "https://api.deepseek.com/v1" // Verify the actual API endpoint
    
    func generateStory(prompt: String) async throws -> String {
        let url = URL(string: "\(baseURL)/chat/completions")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let requestBody: [String: Any] = [
            "model": "deepseek-chat", // Verify the correct model name
            "messages": [
                ["role": "system", "content": "You are a children's story writer. Create simple, fun stories for kids aged 5-7 based on the user's input. Keep stories under 200 words with 3 paragraphs max."],
                ["role": "user", "content": prompt]
            ],
            "max_tokens": 500,
            "temperature": 0.7
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        if let jsonResponse = try JSONSerialization.jsonObject(with: data) as? [String: Any],
           let choices = jsonResponse["choices"] as? [[String: Any]],
           let firstChoice = choices.first,
           let message = firstChoice["message"] as? [String: Any],
           let content = message["content"] as? String {
            return content
        }
        
        throw URLError(.cannotParseResponse)
    }
}
