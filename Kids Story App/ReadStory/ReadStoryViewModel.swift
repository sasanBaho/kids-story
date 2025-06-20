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

enum BGMusicType: String, CaseIterable {
    case Amberlight, Lovely, Reverie, Shindao
    var displayName: String { rawValue.capitalized }
}

@MainActor
class ReadStoryViewModel: NSObject, ObservableObject {
    @Published var voice: OpenAITTS.VoiceType
    @Published var bgMusic: BGMusicType = .Amberlight
    @Published var generatedStory = ""
    @Published var errorMessage: String?
    @Published var fontSize: CGFloat = 18
    @Published var isDarkMode = false
    @Published var isBookmarked = false
    @Published var isPlaying = false
    @Published var isAudioLoading = false
    @Published var isPlayingBGM = false
    @Published var isLoadingBGM = false
    
    // MARK: - Private Properties
    private let openAITTS = OpenAITTS()
    private let db = Firestore.firestore()
    private var audioSession = AVAudioSession.sharedInstance()
    private let storyText: String
    private let storyTitle: String
    private var playbackTimer: Timer?
    private var playerReady = false
    private var audioData: Data?
    private var bgmPlayer: AVAudioPlayer?
    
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
        playBackgroundMusic()
        
        // If already playing, stop both story audio & BGM
        if isPlaying {
            pauseAudio()
            stopBackgroundMusic()
            return
        }

        // If TTS is already loaded, just start playback & BGM
        if playerReady {
            playAudio()
            return
        }
        
        // Otherwise, kick off loading + playback
        isAudioLoading = true
        
        Task {
            do {
                // Generate speech data
                audioData = try await openAITTS.generateSpeech(
                    from: storyTitle + " " + storyText,
                    voice: voice
                )

                // Create & prepare the audio player
                audioPlayer = try AVAudioPlayer(
                    data: audioData!,
                    fileTypeHint: AVFileType.mp3.rawValue
                )
                audioPlayer?.delegate = self
                audioPlayer?.prepareToPlay()

                // Mark as ready & stop spinner
                playerReady = true
                isAudioLoading = false

                // Now actually play
                playAudio()
                playBackgroundMusic()
            } catch {
                // On error, reset flags so user can retry
                errorMessage = error.localizedDescription
                playerReady = false
                isAudioLoading = false
            }
        }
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
    
    func playBackgroundMusic() {
        guard bgmPlayer == nil else {
            bgmPlayer?.play()
            isPlayingBGM = true
            return
        }
        
        isLoadingBGM = true
        do {
            let url = Bundle.main.url(forResource: bgMusic.rawValue, withExtension: "mp3")
            guard let audioURL = url else {
                throw TTSAudioError.invalidURL
            }
            bgmPlayer = try AVAudioPlayer(contentsOf: audioURL)
            bgmPlayer?.numberOfLoops = -1 // loop forever
            bgmPlayer?.volume = 0.1
            bgmPlayer?.prepareToPlay()
            bgmPlayer?.play()
            isPlayingBGM = true
        } catch {
            errorMessage = "BGM error: \(error.localizedDescription)"
        }
        isLoadingBGM = false
    }

    func stopBackgroundMusic() {
        bgmPlayer?.stop()
        isPlayingBGM = false
        bgmPlayer = nil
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
