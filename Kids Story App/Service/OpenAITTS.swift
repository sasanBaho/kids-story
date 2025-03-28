//
//  OpenAITTS.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-18.
//

import AVFoundation
import Foundation

enum TTSAudioError: Error {
    case invalidURL
    case audioPlaybackFailed
    case apiError(Error)
    case invalidResponse
}

class OpenAITTS: NSObject, ObservableObject {
    private let apiKey = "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"
    @Published var isPlaying: Bool = false
    
    func generateSpeech(text: String, voice: String = "alloy", speechRate: Float = 0.7) async throws -> Data {
        guard let url = URL(string: "https://api.openai.com/v1/audio/speech") else {
            throw TTSAudioError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        let parameters: [String: Any] = [
            "model": "tts-1",
            "input": text,
            "voice": voice,
            "response_format": "mp3",
            "rate": speechRate
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: parameters)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw TTSAudioError.invalidResponse
        }

        return data
    }
}
