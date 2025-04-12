//
//  StoryIdeaViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-04-09.
//

import FirebaseFirestore
import SwiftUICore

struct StoryCategory: Identifiable {
    var id: String // category name
    var ideas: [String]
}

class StoryIdeaViewModel: ObservableObject {
    
    @Published var storyIdeaCategories: [StoryCategory] = []
    @Published var errorMessage: String?
    
    private let db = Firestore.firestore()
    let cardColors: [Color] = [.blue, .green, .purple, .orange, .pink, .teal, .indigo, .gray, .orange]
    let randomCardWidths: [CGFloat] = [1.1, 1.5, 1.2, 1.08, 1.4, 1.1, 1.2, 1.5]
    let icon: [String] = ["adventure", "biography", "country", "custom", "friendship", "motivation", "hardwork", "creativity"]
    
    
    func fetchStoryCategories() {
        let docRef = db.collection("story_ideas").document("category")
        
        docRef.getDocument { document, error in
            if let error = error {
                self.errorMessage = "Error fetching: \(error.localizedDescription)"
                return
            }
            
            guard let data = document?.data() else {
                self.errorMessage = "No data found."
                return
            }
            
            var tempCategories: [StoryCategory] = []
            
            for (key, value) in data {
                if let ideas = value as? [String] {
                    let category = StoryCategory(id: key, ideas: ideas)
                    tempCategories.append(category)
                }
            }
            
            self.storyIdeaCategories = tempCategories.sorted { $0.id < $1.id } // Optional: sort alphabetically
        }
    }
    
}
