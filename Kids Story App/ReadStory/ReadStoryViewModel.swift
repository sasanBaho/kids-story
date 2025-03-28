//
//  ReadStoryViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-14.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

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
    
    private let db = Firestore.firestore()
    
    private var storyId: String {
        return db.collection("stories").document().documentID
    }
    
//    func togglePlay(with storyText: String) {
//            if isPlaying {
//                audioPlayer.player?.pause()
//                isPlaying = false
//            } else {
//                if let cachedURL = cachedAudioURL {
//                    audioPlayer.playAudio(from: cachedURL)
//                    isPlaying = true
//                } else {
//                    isAudioLoading = true
//                    OpenAITTS.shared.synthesizeSpeech(text: storyText, voice: selectedVoice.rawValue) { [weak self] url in
//                        DispatchQueue.main.async {
//                            self?.isAudioLoading = false
//                            if let url = url {
//                                self?.cachedAudioURL = url
//                                self?.audioPlayer.playAudio(from: url)
//                                self?.isPlaying = true
//                            }
//                        }
//                    }
//                }
//            }
//        }
    
//    /// **Preload Audio to Reduce Delay**
//        func preloadAudio(for storyText: String) {
//            isAudioLoading = true
//            OpenAITTS.shared.synthesizeSpeech(text: storyText, voice: selectedVoice.rawValue) { [weak self] url in
//                DispatchQueue.main.async {
//                    self?.isAudioLoading = false
//                    self?.cachedAudioURL = url
//                }
//            }
//        }

}
