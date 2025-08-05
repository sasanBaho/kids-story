//
//  ReadStoryViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-14.
//

import SwiftUI
import FirebaseFirestore
import AVFoundation
import FirebaseStorage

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
    // MARK: Dependencies
    private unowned let storyVM: GenerateStoryViewModel
    private let subscriptionManager: SubscriptionManager
    
    @Published var generatedStory = ""
    @Published var errorMessage: String?
    @Published var fontSize: CGFloat = 18
    @Published var isLightMode = true
    @Published var isBookmarked = false
    @Published var savedStoryId: String?
    @Published var isPlaying = false
    @Published var isAudioLoading = false
    @Published var isPlayingBGM = false
    @Published var isLoadingBGM = false
    @Published var audioProgress: Double = 0.0
    @Published var audioDuration: Double = 0.0
    @Published var playerReady = false
    @Published var bgMusic: BGMusicType {
        didSet { UserDefaults.standard.set(bgMusic.rawValue, forKey: "bgMusic") }
    }
    
    
    // MARK: - Private Properties
    private let openAITTS = OpenAITTS()
    private var audioPlayer: AVAudioPlayer?
    private let db = Firestore.firestore()
    private var audioSession = AVAudioSession.sharedInstance()
    private var audioData: Data?
    private var playbackTimer: Timer?
    private var bgmPlayer: AVAudioPlayer?
    private var audioCredits: AudioCreditsModel? = nil
    private var userId: String? = nil
    private var audioURL: String? = nil
    
    private var isSubscribed: Bool {
        subscriptionManager.isSubscribed
    }
    
    init(storyVM: GenerateStoryViewModel, subscriptionManager: SubscriptionManager, audioCredits: AudioCreditsModel, userId: String?) {
        self.storyVM = storyVM
        self.subscriptionManager = subscriptionManager
        self.audioCredits = audioCredits
        self.userId = userId
        self.bgMusic = BGMusicType(rawValue: UserDefaults.standard.string(forKey: "bgMusic") ?? BGMusicType.Shindao.rawValue) ?? .Reverie

        super.init()
        try? audioSession.setCategory(.playback, mode: .default)
        try? audioSession.setActive(true)
    }
    
    deinit {
        playbackTimer?.invalidate()
    }
    
    func playAudio(skipPermissionCheck: Bool = false) {
        UIApplication.shared.isIdleTimerDisabled = true
        guard let player = audioPlayer, playerReady else { return }
        
        if !skipPermissionCheck {
            guard isSubscribed || (audioCredits?.freeAudioPlayCount ?? 0) > 0 else {
                errorMessage = NSLocalizedString("ve_used_all", comment: "")
                return
            }
        }
        
        // Ensure audio session is properly configured
        do {
            try audioSession.setCategory(.playback, mode: .default, options: [.duckOthers])
            try audioSession.setActive(true)
            
            if !player.play() {
                errorMessage = NSLocalizedString("playback_failed_start", comment: "")
            } else {
                isPlaying = true
            }
            
            startProgressTimer()
            
            audioDuration = player.duration
            audioProgress = player.currentTime
            
        } catch {
            errorMessage = "\(NSLocalizedString("playback_failed_start", comment: ""))  \(error.localizedDescription)"
        }
    }
    
    func togglePlayback() {
        playBackgroundMusic()

        if isPlaying {
            stopAllPlayback()
            return
        }

        if playerReady {
            playIfPermitted()
            return
        }

        if let url = storyVM.audioURL, !url.isEmpty {
            loadAndPlayStoredAudio(from: url)
            return
        }

        generateAndPlayTTS()
    }
    
    private func stopAllPlayback() {
        pauseAudio()
        stopBackgroundMusic()
        isPlaying = false
        UIApplication.shared.isIdleTimerDisabled = false
    }

    private func playIfPermitted() {
        guard isSubscribed || (audioCredits?.freeAudioPlayCount ?? 0) > 0 else {
            errorMessage = NSLocalizedString("ve_used_all", comment: "")
            return
        }
        playAudio()
        isPlaying = true
        UIApplication.shared.isIdleTimerDisabled = true
    }

    private func loadAndPlayStoredAudio(from url: String) {
        isAudioLoading = true
        Task {
            do {
                try await loadAudioFromURL(url)
                isAudioLoading = false
                playAudio(skipPermissionCheck: true)
                isPlaying = true
            } catch {
                errorMessage = "\(NSLocalizedString("playback_failed_start", comment: ""))  \(error.localizedDescription)"
                isAudioLoading = false
            }
        }
    }
    
    private func generateAndPlayTTS() {
        isAudioLoading = true
        Task {
            do {
                let fullText = storyVM.storyTitle + " " + storyVM.storyText
                audioData = try await openAITTS.generateSpeech(
                    from: fullText,
                    voice: storyVM.selectedVoice
                )

                audioPlayer = try AVAudioPlayer(
                    data: audioData!,
                    fileTypeHint: AVFileType.mp3.rawValue
                )
                audioPlayer?.delegate = self
                audioPlayer?.prepareToPlay()

                playerReady = true
                isAudioLoading = false

                playAudio()
                isPlaying = true
                
                try await countUserPlayedAudio()

                if !isSubscribed, let uid = userId {
                    await audioCredits?.decrementCredits(for: uid)
                }
            } catch {
                errorMessage = error.localizedDescription
                playerReady = false
                isAudioLoading = false
            }
        }
    }

    func pauseAudio() {
        audioPlayer?.pause()
        stopProgressTimer()
        isPlaying = false
    }

    func stopAudio() {
        audioPlayer?.stop()
        audioPlayer?.currentTime = 0
        stopProgressTimer()
        isPlaying = false
        audioProgress = 0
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
            bgmPlayer?.volume = 0.07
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
        let user = try AuthenticationManager.shared.getAuthenticatedUser()
        let userId = user.uid
        let storyRef = db.collection("stories").document()
        let storyId = storyRef.documentID
        
        // 1. Upload audio to Firebase Storage
        var audioURLString: String? = nil
        if let audioData = audioData {
            let storageRef = Storage.storage().reference()
                .child("story_audios/\(storyId).mp3")
            
            _ = try await storageRef.putDataAsync(audioData)
            audioURLString = try await storageRef.downloadURL().absoluteString
        }

        let story = StoryModel(
            storyId: storyId,
            userId: userId,
            created_date: Timestamp(),
            description: storyDescription,
            language: storyLanguage,
            title: storyTitle,
            text: storyText,
            audioURL: audioURLString
        )
        
        try await storyRef.setData([
            "storyId": story.storyId,
            "userId": story.userId,
            "created_date": story.created_date,
            "description": story.description,
            "language": story.language,
            "title": story.title,
            "text": story.text,
            "audioURL": audioURLString ?? ""
        ])
        
        try await db.collection("users").document(userId).updateData([
            "storiesId": FieldValue.arrayUnion([story.storyId])
        ])
        
        return storyId
    }
    
    func deleteStoryFromFirestore(_ storyId: String, audioURL: String?) async throws {
        let user = try AuthenticationManager.shared.getAuthenticatedUser()
        let userId = user.uid

        // 1. Delete story from "stories" collection
        try await db.collection("stories").document(storyId).delete()

        // 2. Remove story ID from user's storiesId array
        try await db.collection("users").document(userId).updateData([
            "storiesId": FieldValue.arrayRemove([storyId])
        ])
        
        // 3. Delete associated audio from Firebase Storage (if available)
        if let urlString = audioURL,
           let url = URL(string: urlString),
           let path = url.pathComponents.last,
           !path.isEmpty {
            
            let storageRef = Storage.storage().reference().child("story_audios/\(storyId).mp3")
            do {
                try await storageRef.delete()
                print("Audio deleted successfully for story: \(storyId)")
            } catch {
                print("Failed to delete audio from storage: \(error.localizedDescription)")
                // Optional: You can choose to rethrow or ignore
            }
        }
    }
    
    func countUserPlayedAudio() async throws {
        // 1. Get current user
        let user = try AuthenticationManager.shared.getAuthenticatedUser()
        let userDocRef = db.collection("users").document(user.uid)

        // 2. Atomically increment the audioPlayedCount field by 1
        try await userDocRef.updateData([
            "audioPlayedCount": FieldValue.increment(Int64(1))
        ])
    }

    
    func seek(to time: Double) {
        audioPlayer?.currentTime = time
        audioProgress = time
    }
    
    func loadAudioFromURL(_ urlString: String) async throws {
        guard let url = URL(string: urlString) else { throw TTSAudioError.invalidURL }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        self.audioData = data
        
        audioPlayer = try AVAudioPlayer(data: data, fileTypeHint: AVFileType.mp3.rawValue)
        audioPlayer?.delegate = self
        audioPlayer?.prepareToPlay()
        playerReady = true
    }
    
    private func startProgressTimer() {
        stopProgressTimer()

        playbackTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self = self,
                      let player = self.audioPlayer,
                      player.isPlaying else { return }

                self.audioProgress = player.currentTime
                self.audioDuration = player.duration
            }
        }

        RunLoop.main.add(playbackTimer!, forMode: .common)
    }

    private func stopProgressTimer() {
        playbackTimer?.invalidate()
        playbackTimer = nil
    }


}

extension ReadStoryViewModel: @preconcurrency AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        isPlaying = false
        stopProgressTimer()
        audioProgress = 0
    }
    
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        errorMessage = "Audio error: \(error?.localizedDescription ?? "Unknown error")"
        isPlaying = false
        playerReady = false
    }
}
