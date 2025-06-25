//
//  OpenAITTS.swift
//
//  Created by Sasan Baho on 2025-04-05.
//

import Foundation

class OpenAITTS {
    private let apiKey: String = {
        guard let key = Bundle.main.object(
          forInfoDictionaryKey: "OpenAIApiKey"
        ) as? String, !key.isEmpty else {
          fatalError("Missing OpenAIApiKey in Info.plist")
        }
        return key
      }()

    private let baseURL = "https://api.openai.com/v1/audio/speech"
    
    // Not giveing option to the users to use these VoiceTypes for version 1
    enum VoiceType: String, CaseIterable {
        case alloy, echo, fable, onyx, nova, shimmer
        var displayName: String { rawValue.capitalized }
    }
    
    func generateSpeech(from text: String, voice: VoiceType = .nova) async throws -> Data {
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
        
        let requestBody: [String: Any] = [
            "model": "tts-1",
            "input": text,
            "voice": voice.rawValue,
            "response_format": "mp3",
            "speed": 0.8,
            "quality": "low"
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            
            return data
        } catch {
            throw error
        }
    }
}
