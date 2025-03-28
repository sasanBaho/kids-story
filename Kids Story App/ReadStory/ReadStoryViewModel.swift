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
    
    private var audioPlayer = AudioPlayer()
    private var cachedAudioURL: URL?
    
    private var storyId: String {
        return db.collection("stories").document().documentID
    }
    
    func togglePlay(with storyText: String) {
            if isPlaying {
                audioPlayer.player?.pause()
                isPlaying = false
            } else {
                if let cachedURL = cachedAudioURL {
                    audioPlayer.playAudio(from: cachedURL)
                    isPlaying = true
                } else {
                    isAudioLoading = true
                    OpenAITTS.shared.synthesizeSpeech(text: storyText, voice: selectedVoice.rawValue) { [weak self] url in
                        DispatchQueue.main.async {
                            self?.isAudioLoading = false
                            if let url = url {
                                self?.cachedAudioURL = url
                                self?.audioPlayer.playAudio(from: url)
                                self?.isPlaying = true
                            }
                        }
                    }
                }
            }
        }
    
    /// **Preload Audio to Reduce Delay**
        func preloadAudio(for storyText: String) {
            isAudioLoading = true
            OpenAITTS.shared.synthesizeSpeech(text: storyText, voice: selectedVoice.rawValue) { [weak self] url in
                DispatchQueue.main.async {
                    self?.isAudioLoading = false
                    self?.cachedAudioURL = url
                }
            }
        }

    
    private let db = Firestore.firestore()
    
    /// **Fetch Like Status**
    private func fetchLikeStatus() {
        guard let user = Auth.auth().currentUser else { return }
        let storyRef = db.collection("stories").document(storyId)
        
        storyRef.getDocument { snapshot, error in
            guard let data = snapshot?.data(), error == nil else { return }
            let likes = data["likes"] as? [String] ?? []
            DispatchQueue.main.async {
                self.isLiked = likes.contains(user.uid)
            }
        }
    }
    
    /// **Toggle Like Status**
    func toggleLike() async {
        guard let user = Auth.auth().currentUser else { return }
        
        let previousLikeStatus = isLiked
        DispatchQueue.main.async {
            self.isLiked.toggle()
        }
        
        do {
            if isLiked {
                try await likeStory(userId: user.uid, storyId: storyId)
            } else {
                try await unlikeStory(userId: user.uid, storyId: storyId)
            }
        } catch {
            print("Error toggling like: \(error.localizedDescription)")
            DispatchQueue.main.async {
                self.isLiked = previousLikeStatus
            }
        }
    }
    
    /// **Toggle Bookmark**
    func toggleBookmark() {
        isBookmarked.toggle()
    }
    
    /// **Share Story**
    func shareStory() {
        let activityVC = UIActivityViewController(activityItems: [storyTitle, storyText], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            rootViewController.present(activityVC, animated: true)
        }
    }
    
    /// **Like a Story**
    private func likeStory(userId: String, storyId: String) async throws {
        guard !storyId.isEmpty else {
            print("Error: Story ID is empty")
            return
        }
        
        let storyRef = db.collection("stories").document(storyId)
        
        _ = try await db.runTransaction({ (transaction, errorPointer) -> Any? in
            do {
                let storySnapshot = try transaction.getDocument(storyRef)
                
                // Ensure the document exists
                guard storySnapshot.exists else {
                    print("Error: Story not found")
                    return nil
                }
                
                // Fetch current likes
                var likes = storySnapshot.data()?["likes"] as? [String] ?? []
                
                if !likes.contains(userId) {
                    likes.append(userId)
                    transaction.updateData([
                        "likes": likes,
                        "likesCount": FieldValue.increment(Int64(1)) // Track total likes count
                    ], forDocument: storyRef)
                }
                
            } catch {
                print("Error liking story: \(error.localizedDescription)")
                return nil
            }
            return nil
        })
    }
    
    /// **Unlike a Story**
    private func unlikeStory(userId: String, storyId: String) async throws {
        guard !storyId.isEmpty else {
            print("Error: Story ID is empty")
            return
        }
        
        let storyRef = db.collection("stories").document(storyId)
        
        _ = try await db.runTransaction({ (transaction, errorPointer) -> Any? in
            do {
                let storySnapshot = try transaction.getDocument(storyRef)
                
                guard storySnapshot.exists else {
                    print("Error: Story not found")
                    return nil
                }
                
                // Fetch likes list
                var likes = storySnapshot.data()?["likes"] as? [String] ?? []
                
                if likes.contains(userId) {
                    likes.removeAll { $0 == userId }
                    transaction.updateData([
                        "likes": likes,
                        "likesCount": FieldValue.increment(Int64(-1)) // Decrease like count
                    ], forDocument: storyRef)
                }
                
            } catch {
                print("Error unliking story: \(error.localizedDescription)")
                return nil
            }
            return nil
        })
    }
}
