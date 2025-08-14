//
//  File.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-08-13.
//

import Foundation

final class OpenAIService {
    // Set your OpenAI API key in Info.plist with key: "OpenAIAPIKey"
    private let apiKey: String = {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "OpenAIApiKey") as? String,
              !key.isEmpty else {
            fatalError("Missing OpenAIAPIKey in Info.plist")
        }
        return key
    }()

    private let baseURL = URL(string: "https://api.openai.com/v1/chat/completions")!

    struct Message: Codable {
        let role: String
        let content: String
    }

    struct RequestBody: Codable {
        let model: String
        let messages: [Message]
        let temperature: Double
        // You can uncomment this to cap output length if desired:
        // let max_tokens: Int
    }

    struct ResponseBody: Codable {
        struct Choice: Codable {
            struct ChoiceMessage: Codable {
                let role: String
                let content: String
            }
            let index: Int
            let message: ChoiceMessage
            // let finish_reason: String?
        }
        let choices: [Choice]
    }

    enum OpenAIError: Error, LocalizedError {
        case badStatus(code: Int)
        case noContent
        case decodingFailed

        var errorDescription: String? {
            switch self {
            case .badStatus(let code): return "OpenAI request failed with status \(code)."
            case .noContent:          return "OpenAI returned no content."
            case .decodingFailed:     return "Failed to decode OpenAI response."
            }
        }
    }

    /// Generates a story using OpenAI GPT-5 Nano.
    func generateStory(prompt: String) async throws -> String {
        var request = URLRequest(url: baseURL)
        request.httpMethod = "POST"
        request.timeoutInterval = 60
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        // System message is optional but helps steer the model.
        let messages = [
            Message(role: "system", content: "You are a creative children's storyteller. Write vivid, age-appropriate stories."),
            Message(role: "user", content: prompt)
        ]

        let body = RequestBody(
            model: "gpt-4o-mini",
            messages: messages,
            temperature: 0.7
            // max_tokens: 800
        )

        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        if !(200...299).contains(http.statusCode) {
            let body = String(data: data, encoding: .utf8) ?? "<no body>"
            print("OpenAI error (\(http.statusCode)): \(body)")
            throw OpenAIError.badStatus(code: http.statusCode)
        }

        do {
            let decoded = try JSONDecoder().decode(ResponseBody.self, from: data)
            if let content = decoded.choices.first?.message.content, !content.isEmpty {
                return content
            }
            throw OpenAIError.noContent
        } catch {
            throw OpenAIError.decodingFailed
        }
    }
}

