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

enum TTSAudioError: Error {
    case invalidURL
    case audioPlaybackFailed
    case apiError(Error)
    case invalidResponse
}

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
    @Published var selectedVoice: OpenAIVoice = .nova
    
    private let apiKey = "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"
    private let db = Firestore.firestore()
    private var storyId: String {
        return db.collection("stories").document().documentID
    }
    
    private var audioPlayer: AVAudioPlayer?
    private var playbackTime: TimeInterval = 0
    private var isUserStopped = false
    var audioQueue: [Data] = []
    
    func generateSpeechForStory(text: String, voice: String) async throws {
        isUserStopped = false
        audioQueue.removeAll() // Clear any previous audio
        
        let chunks = text.components(separatedBy: ". ")
        for chunk in chunks {
            let audioData = try await generateSpeech(text: chunk, voice: voice)
            audioQueue.append(audioData)
        }
        
        print("✅ \(audioQueue.count) chunks of audio generated.")
    }
    
    // Play audio from queue when requested
    func playSpeech() {
        guard !audioQueue.isEmpty else {
            print("❌ No audio in queue. Call generateSpeechForStory() first.")
            return
        }
        
        if isPlaying {
            print("⚠️ Already playing.")
            return
        }
        
        isPlaying = true
        isUserStopped = false
        Task {
            do {
                try await playQueuedAudio()
            } catch {
                print("❌ Error playing audio: \(error)")
            }
        }
    }
    
    // Stop playback
    func stopSpeech() {
        isUserStopped = true
        audioPlayer?.stop()
        isPlaying = false
        print("🛑 Playback stopped.")
    }
    
    // Generate speech using OpenAI API
    private func generateSpeech(text: String, voice: String) async throws -> Data {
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
            "speed": 0.95
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: parameters)
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw TTSAudioError.invalidResponse
        }
        
        return data
    }
    
    // Play all queued audio data
    private func playQueuedAudio() async throws {
        while !audioQueue.isEmpty && !isUserStopped {
            let audioData = audioQueue.removeFirst()
            try await playSpeechData(audioData: audioData)
        }
        isPlaying = false
    }
    
    // Play a single audio chunk
    private func playSpeechData(audioData: Data) async throws {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
            try AVAudioSession.sharedInstance().setActive(true)
            
            await MainActor.run {
                self.audioPlayer = try? AVAudioPlayer(data: audioData, fileTypeHint: AVFileType.mp3.rawValue)
                self.audioPlayer?.play()
            }
            
            // Wait for the audio to finish playing
            while await isAudioPlaying() {
                try await Task.sleep(nanoseconds: 100_000_000) // Sleep for 0.1s
            }
        } catch {
            throw TTSAudioError.audioPlaybackFailed
        }
    }
    
    private func isAudioPlaying() async -> Bool {
        await MainActor.run { self.audioPlayer?.isPlaying ?? false }
    }
}
