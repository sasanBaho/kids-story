//
//  OpenAITTS.swift
//
//  Created by Sasan Baho on 2025-04-05.
//

import Foundation

class OpenAITTS {
    private let apiKey: String = {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "OpenAIApiKey") as? String, !key.isEmpty else {
            fatalError("Missing OpenAIApiKey in Info.plist")
        }
        return key
    }()

    private let baseURL = "https://api.openai.com/v1/audio/speech"

    enum VoiceType: String, CaseIterable {
        case alloy, echo, fable, onyx, nova, shimmer
        var displayName: String { rawValue }
    }

    func generateSpeech(from text: String, voice: VoiceType = .fable) async throws -> Data {
        guard !text.isEmpty else {
            throw NSError(domain: "OpenAITTS", code: 0, userInfo: [NSLocalizedDescriptionKey: "Empty text input"])
        }

        guard let url = URL(string: baseURL) else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var requestBody: [String: Any] = [
            "model": "tts-1",
            "input": text,
            "voice": voice.rawValue,
            "response_format": "mp3",
            "speed": 0.8
        ]

        // Add quality only if using the HD model
        if requestBody["model"] as? String == "tts-1-hd" {
            requestBody["quality"] = "high"
        }

        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        if httpResponse.statusCode != 200 {
            if let errorJSON = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                print("🔴 OpenAI TTS Error Response:", errorJSON)
            }

            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw NSError(
                domain: "OpenAITTS",
                code: httpResponse.statusCode,
                userInfo: [NSLocalizedDescriptionKey: "Server Error: \(httpResponse.statusCode)\n\(errorMessage)"]
            )
        }

        return data
    }
}
