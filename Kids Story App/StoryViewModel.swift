//
//  StoryViewModel.swift
//  test-deepseek
//
//  Created by Sasan Baho on 2025-04-05.
//

import AVFoundation
import Foundation

@MainActor
final class StoryViewModel: NSObject, ObservableObject {
    // MARK: - Published Properties
    @Published var userInput: String = ""
    @Published var generatedStory: String = ""
    @Published var isLoading: Bool = false
    @Published var isPlaying: Bool = false
    @Published var errorMessage: String?
    @Published var selectedVoice: OpenAITTS.VoiceType = .nova
    @Published var playerReady: Bool = false // New property to expose player state
    
    // MARK: - Private Properties
    private let openAITTS = OpenAITTS()
    private var audioPlayer: AVAudioPlayer?
    private var audioSession = AVAudioSession.sharedInstance()
    
    // MARK: - Public Methods
    func generateStory() async {
        guard !userInput.isEmpty else {
            errorMessage = "Please enter a story idea!"
            return
        }
        
        isLoading = true
        errorMessage = nil
        stopAudio()
        
        do {
            generatedStory = try await DeepSeekService().generateStory(prompt: userInput)
            try await generateAudio()
            playerReady = audioPlayer != nil // Update player state
        } catch {
            errorMessage = "Error: \(error.localizedDescription)"
            playerReady = false
        }
        
        isLoading = false
    }
    
    func playAudio() {
        guard playerReady else { return }
        audioPlayer?.play()
        isPlaying = true
    }
    
    func pauseAudio() {
        audioPlayer?.pause()
        isPlaying = false
    }
    
    func stopAudio() {
        audioPlayer?.stop()
        audioPlayer?.currentTime = 0
        isPlaying = false
    }
    
    func togglePlayback() {
        isPlaying ? pauseAudio() : playAudio()
    }
    
    // MARK: - Private Methods
    private func setupAudioSession() {
        do {
            try audioSession.setCategory(.playback, mode: .default)
            try audioSession.setActive(true)
        } catch {
            errorMessage = "Audio setup failed: \(error.localizedDescription)"
        }
    }
    
    private func generateAudio() async throws {
        let audioData = try await openAITTS.generateSpeech(from: generatedStory, voice: selectedVoice)
        audioPlayer = try AVAudioPlayer(data: audioData, fileTypeHint: AVFileType.mp3.rawValue)
        audioPlayer?.prepareToPlay()
        audioPlayer?.delegate = self
    }
}

extension StoryViewModel: @preconcurrency AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        isPlaying = false
    }
    
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        errorMessage = "Audio error: \(error?.localizedDescription ?? "Unknown error")"
        isPlaying = false
        playerReady = false
    }
}
