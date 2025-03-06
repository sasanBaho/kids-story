//
//  APIService.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-02.
//

import Foundation

class APIService {
    private let apiKey = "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"
    private let baseURL = URL(string: "https://api.openai.com/v1/chat/completions")!

    func sendMessage(messages: [ChatRequest.Message]) async throws -> ChatResponse {
        var request = URLRequest(url: baseURL)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let chatRequest = ChatRequest(model: "gpt-4o-mini", messages: messages)

        do {
            request.httpBody = try JSONEncoder().encode(chatRequest)
        } catch {
            throw APIError.encodingError(error)
        }

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                throw APIError.httpError(response)
            }

            let chatResponse = try JSONDecoder().decode(ChatResponse.self, from: data)
            return chatResponse
        } catch {
            if let decodingError = error as? DecodingError {
                throw APIError.decodingError(decodingError)
            } else {
                throw APIError.networkError(error)
            }
        }
    }
}

enum APIError: Error {
    case encodingError(Error)
    case decodingError(DecodingError)
    case networkError(Error)
    case httpError(URLResponse?)
}

struct ChatRequest: Encodable {
    let model: String
    let messages: [Message]

    struct Message: Encodable {
        let role: String
        let content: String
    }
}

struct ChatResponse: Decodable {
    let choices: [Choice]

    struct Choice: Decodable {
        let message: Message

        struct Message: Decodable {
            let role: String
            let content: String
        }
    }
}
