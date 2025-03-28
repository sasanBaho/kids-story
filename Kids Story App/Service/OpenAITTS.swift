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

class OpenAITTS: NSObject, ObservableObject, @unchecked Sendable {
    private let apiKey = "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"
    var audioPlayer: AVAudioPlayer?
    @Published var isPlaying: Bool = false
    var playbackTime: TimeInterval = 0
    private var isUserStopped = false

    func generateAndPlaySpeech(text: String, voice: String = "alloy") async throws {
        let chunks = text.components(separatedBy: ". ")
        var audioQueue: [Data] = []
        
        for chunk in chunks {
            if isUserStopped {
                break
            }

            // Start downloading the next chunk asynchronously
            let audioData = try await generateSpeech(text: chunk, voice: voice)
            audioQueue.append(audioData)

            // If it's the first chunk, start playing immediately
            if audioQueue.count == 1 {
                try await playQueuedAudio(&audioQueue)
            }
        }

        isUserStopped = false
    }


    func generateSpeech(text: String, voice: String = "alloy") async throws -> Data {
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
            "response_format": "mp3"
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: parameters)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw TTSAudioError.invalidResponse
        }

        return data
    }

    func playSpeechData(audioData: Data) async throws {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
            try AVAudioSession.sharedInstance().setActive(true)

            // Ensure player is created and used on the main thread
            await MainActor.run {
                let player = try? AVAudioPlayer(data: audioData, fileTypeHint: AVFileType.mp3.rawValue)
                self.audioPlayer = player
                self.audioPlayer?.play()
                self.isPlaying = true
            }

            // Wait for the audio to finish playing
            while await isAudioPlaying() {
                try await Task.sleep(nanoseconds: 100_000_000) // Sleep for 0.1s
            }

            // Stop playing state on the main thread
            await MainActor.run {
                self.isPlaying = false
            }

        } catch {
            throw TTSAudioError.audioPlaybackFailed
        }
    }

    private func isAudioPlaying() async -> Bool {
        await MainActor.run { self.audioPlayer?.isPlaying ?? false }
    }
    
    private func playQueuedAudio(_ audioQueue: inout [Data]) async throws {
        while !audioQueue.isEmpty {
            let audioData = audioQueue.removeFirst()
            try await playSpeechData(audioData: audioData)
        }
    }
    
    func stopSpeech() {
        if isPlaying, let player = audioPlayer {
            player.stop()
            playbackTime = player.currentTime
            isPlaying = false
            isUserStopped = true;
        }
    }

    func resumeSpeech() {
        if !isPlaying, let player = audioPlayer {
            player.currentTime = playbackTime
            player.play()
            isPlaying = true
            isUserStopped = false;
        }
    }

    func playSpeech() {
        if let player = audioPlayer {
            player.play()
            isPlaying = true;
            isUserStopped = false;
        }
    }
}

extension OpenAITTS: AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            self.isPlaying = false
            self.playbackTime = 0
        }
    }
}
