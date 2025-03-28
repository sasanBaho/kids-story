//
//  OpenAITTS.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-18.
//

import Foundation

class OpenAITTS: ObservableObject {
    static let shared = OpenAITTS()
    private let apiKey = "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"
    
    func synthesizeSpeech(text: String, voice: String, completion: @escaping (URL?) -> Void) {
        let url = URL(string: "https://api.openai.com/v1/audio/speech")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        let parameters: [String: Any] = [
            "model": "tts-1",
            "input": text,
            "voice": voice
        ]

        guard let httpBody = try? JSONSerialization.data(withJSONObject: parameters) else { return }
        request.httpBody = httpBody

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let data = data else {
                print("No data received")
                completion(nil)
                return
            }
            
            let tempFileURL = FileManager.default.temporaryDirectory.appendingPathComponent("speech.mp3")
            
            do {
                try data.write(to: tempFileURL)
                completion(tempFileURL)
            } catch {
                print("Error saving file: \(error)")
                completion(nil)
            }
        }
        task.resume()
    }
}
