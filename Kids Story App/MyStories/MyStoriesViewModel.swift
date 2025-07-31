//
//  MyStoriesViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-16.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage

class MyStoriesViewModel: ObservableObject {
    @Published var stories: [StoryModel] = []
    @Published var filteredStories: [StoryModel] = []
    @Published var selectedLanguage: String = NSLocalizedString("all", comment: "")
    @Published var isLoading: Bool = false
    @Published var isSignedIn: Bool = false
    @Published var hasFetchedStories: Bool = false
    
    private let db = Firestore.firestore()
    
    init() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleNewStory), name: .newStoryAdded, object: nil)
    }

    @objc private func handleNewStory() {
        Task {
            await MainActor.run {
                self.isLoading = true
            }
            await fetchUserStories()
        }
    }

    func fetchUserStories() async {
        do {
            let user = try AuthenticationManager.shared.getAuthenticatedUser()
            let userId = user.uid
            
            let userDoc = try await db.collection("users").document(userId).getDocument()
            
            if let storyIds = userDoc.data()?["storiesId"] as? [String] {
                var fetchedStories: [StoryModel] = []
                
                for storyId in storyIds {
                    let storyDoc = try await db.collection("stories").document(storyId).getDocument()
                    
                    if let data = storyDoc.data() {
                        let story = StoryModel(
                            storyId: data["storyId"] as? String ?? "",
                            userId: data["userId"] as? String ?? "",
                            created_date: data["created_date"] as? Timestamp ?? Timestamp(),
                            description: data["description"] as? String ?? "",
                            language: data["language"] as? String ?? "",
                            title: data["title"] as? String ?? "", 
                            text: data["text"] as? String ?? "",
                            audioURL: data["audioURL"] as? String
                        )
                        fetchedStories.append(story)
                    }
                } 
                // Sort stories by date (most recent first)
                fetchedStories.sort { $0.created_date.dateValue() > $1.created_date.dateValue() }
                
                await MainActor.run {
                    isLoading = false
                    self.stories = fetchedStories
                    self.selectedLanguage = NSLocalizedString("all", comment: "")
                    self.filterStoriesByLanguage()
                    self.hasFetchedStories = true
                }
            }
        } catch {
            print("Error fetching user stories: \(error.localizedDescription)")
        }
    }
    
    func deleteStory(_ story: StoryModel) {
        Task {
            do {
                let user = try AuthenticationManager.shared.getAuthenticatedUser()
                let userId = user.uid
                
                // 1. Delete the story document from the "stories" collection
                try await db.collection("stories").document(story.storyId).delete()
                
                // 2. Remove the storyId from the user's "storiesId" array
                try await db.collection("users").document(userId).updateData([
                    "storiesId": FieldValue.arrayRemove([story.storyId])
                ])
                
                if let audioURL = story.audioURL {
                    let storageRef = Storage.storage().reference().child("story_audios/\(story.storyId).mp3")
                    try? await storageRef.delete()
                }
                
                // 3. Remove the story locally
                await MainActor.run {
                    if let index = stories.firstIndex(where: { $0.storyId == story.storyId }) {
                        stories.remove(at: index)
                    }
                    filterStoriesByLanguage()
                }
                                
            } catch {
                print("Error deleting story: \(error.localizedDescription)")
            }
        }
    }
    
    // Function to filter stories by selected language
    func filterStoriesByLanguage() {
        if selectedLanguage == NSLocalizedString("all", comment: "") {
            filteredStories = stories
        } else {
            filteredStories = stories.filter { $0.language == selectedLanguage }
        }
    }
    
    // Get list of available languages for the picker
    func getAvailableLanguages() -> [String] {
        let languages = Set(stories.map { $0.language }).sorted()
        return [NSLocalizedString("all", comment: "")] + languages
    }
    
    func signInAnonymous() async throws {
        if Auth.auth().currentUser != nil {
            await MainActor.run {
                isSignedIn = true
            }
            return
        }
        
        let authDataResult = try await AuthenticationManager.shared.signInAnonymous()
        try await UserManager.shared.createNewUser(auth: authDataResult)
        await MainActor.run {
            isSignedIn = true
        }
    }
}

