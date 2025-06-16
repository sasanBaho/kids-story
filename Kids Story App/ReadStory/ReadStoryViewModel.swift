//
//  ReadStoryViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-14.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import AVFoundation

enum TTSAudioError: Error {
    case invalidURL
    case audioPlaybackFailed
    case apiError(Error)
    case invalidResponse
}

@MainActor
class ReadStoryViewModel: NSObject, ObservableObject {
    @Published var fontSize: CGFloat = 18
    @Published var isDarkMode = false
    @Published var isBookmarked = false
    @Published var generatedStory: String = ""
    @Published var isPlaying = false
    @Published var isAudioLoading = true
    @Published var errorMessage: String?
    @Published var voice: OpenAITTS.VoiceType
    @Published var playerReady: Bool = false
    
    // MARK: - Private Properties
    private let storyText: String
    private let storyTitle: String
    private let openAITTS = OpenAITTS()
    private let db = Firestore.firestore()
    private var audioSession = AVAudioSession.sharedInstance()
    private var playbackTimer: Timer?
    private var audioData: Data?
    
    var audioPlayer: AVAudioPlayer?
    var storyId: String
    
    init(storyId: String, storyText: String, storyTitle: String, voice: OpenAITTS.VoiceType) {
        self.storyId = storyId
        self.storyText = storyText
        self.storyTitle = storyTitle
        self.voice = voice
        super.init()
        setupAudioSession()
    }
    
    deinit {
        playbackTimer?.invalidate()
    }
    
    func prepareAudio() {
        guard audioData == nil else { return } // Don't reload if we already have audio
        
        isAudioLoading = true
        errorMessage = nil
        
        Task {
            do {
                // Preload audio data
                audioData = try await openAITTS.generateSpeech(
                    from: storyTitle + " " + storyText,
                    voice: voice
                )
                
                // Create player with preloaded data
                audioPlayer = try AVAudioPlayer(data: audioData!, fileTypeHint: AVFileType.mp3.rawValue)
                audioPlayer?.prepareToPlay()
                audioPlayer?.delegate = self
                playerReady = true
                
            } catch {
                errorMessage = error.localizedDescription
                playerReady = false
            }
            
            isAudioLoading = false
        }
    }
    
    func playAudio() {
        guard let player = audioPlayer, playerReady else { return }
        
        // Ensure audio session is properly configured
        do {
            try audioSession.setCategory(.playback, mode: .default, options: [.duckOthers])
            try audioSession.setActive(true)
            
            if !player.play() {
                errorMessage = "Playback failed to start"
            } else {
                isPlaying = true
            }
        } catch {
            errorMessage = "Audio session error: \(error.localizedDescription)"
        }
    }
    
    func togglePlayback() {
        isPlaying ? pauseAudio() : playAudio()
    }
    
    func pauseAudio() {
        audioPlayer?.pause()
        playbackTimer?.invalidate()
        isPlaying = false
    }
    
    func stopAudio() {
        audioPlayer?.stop()
        audioPlayer?.currentTime = 0
        playbackTimer?.invalidate()
        isPlaying = false
    }
    
    private func setupAudioSession() {
        do {
            try audioSession.setCategory(.playback, mode: .default)
            try audioSession.setActive(true)
        } catch {
            errorMessage = "Audio setup failed: \(error.localizedDescription)"
        }
    }
    
    func saveStoryToFirestore(
        storyText: String,
        storyTitle: String,
        storyLanguage: String,
        storyDescription: String
    ) async throws -> String {
        guard let userId = Auth.auth().currentUser?.uid else {
            throw NSError(domain: "Auth", code: 0, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        let storyRef = db.collection("stories").document()
        let storyId = storyRef.documentID

        let story = StoryModel(
            storyId: storyId,
            userId: userId,
            created_date: Timestamp(),
            description: storyDescription,
            language: storyLanguage,
            title: storyTitle,
            text: storyText
        )
        
        try await storyRef.setData([
            "storyId": story.storyId,
            "userId": story.userId,
            "created_date": story.created_date,
            "description": story.description,
            "language": story.language,
            "title": story.title,
            "text": story.text
        ])
        
        try await db.collection("users").document(userId).updateData([
            "storiesId": FieldValue.arrayUnion([story.storyId])
        ])
        
        return storyId
    }

    
    func deleteStoryFromFirestore(_ storyId: String) async throws {
        guard let userId = Auth.auth().currentUser?.uid else {
            throw NSError(domain: "Auth", code: 0, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }

        // 1. Delete story from "stories" collection
        try await db.collection("stories").document(storyId).delete()

        // 2. Remove story ID from user's storiesId array
        try await db.collection("users").document(userId).updateData([
            "storiesId": FieldValue.arrayRemove([storyId])
        ])
    }
    
}

extension ReadStoryViewModel: @preconcurrency AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        isPlaying = false
    }
    
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        errorMessage = "Audio error: \(error?.localizedDescription ?? "Unknown error")"
        isPlaying = false
        playerReady = false
    }
}
