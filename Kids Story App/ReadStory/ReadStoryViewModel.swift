//
//  ReadStoryViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-14.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import AVFAudio
import AVFoundation

@MainActor
class ReadStoryViewModel: ObservableObject {
    @Published var fontSize: CGFloat = 18
    @Published var isDarkMode = false
    @Published var isLiked = false
    @Published var isBookmarked = false
    @Published var isPlaying = false
    @Published var storyTitle: String = ""
    @Published var storyText: String = ""
    @Published var isLoading = true
    @Published var isAudioLoading = false
    @Published var selectedVoice: OpenAIVoice = .alloy

    private let apiKey = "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"
    private let db = Firestore.firestore()
    private var storyId: String {
        return db.collection("stories").document().documentID
    }

    private var audioPlayer: AVAudioPlayer?
    private var playbackTime: TimeInterval = 0
    private var isUserStopped = false

    // Play and generate speech
    func generateAndPlaySpeech(text: String, voice: String = "alloy") async throws {
        let chunks = text.components(separatedBy: ". ")
        var audioQueue: [Data] = []
        
        // Preload first few chunks before starting playback
        for chunk in chunks.prefix(2) { // Change `2` as needed to determine how many chunks to preload
            let audioData = try await generateSpeech(text: chunk, voice: voice)
            audioQueue.append(audioData)
        }
        
        // Start playing after preloading
        Task {
            try await playQueuedAudio(&audioQueue)
        }

        // Continue loading remaining chunks asynchronously
        for chunk in chunks.dropFirst(2) {
            if isUserStopped {
                break
            }
            
            let audioData = try await generateSpeech(text: chunk, voice: voice)
            audioQueue.append(audioData)
        }

        isUserStopped = false
    }

    // Generate speech data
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

    // Play speech data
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

    // Play all queued audio data
    private func playQueuedAudio(_ audioQueue: inout [Data]) async throws {
        while !audioQueue.isEmpty {
            let audioData = audioQueue.removeFirst()
            try await playSpeechData(audioData: audioData)
        }
    }

    // Stop speech playback
    func stopSpeech() {
        if isPlaying, let player = audioPlayer {
            player.stop()
            playbackTime = player.currentTime
            isPlaying = false
            isUserStopped = true
        }
    }

    // Resume speech playback
    func resumeSpeech() {
        if !isPlaying, let player = audioPlayer {
            player.currentTime = playbackTime
            player.play()
            isPlaying = true
            isUserStopped = false
        }
    }

    // Play speech
    func playSpeech() {
        if let player = audioPlayer {
            player.play()
            isPlaying = true
            isUserStopped = false
        }
    }
}
