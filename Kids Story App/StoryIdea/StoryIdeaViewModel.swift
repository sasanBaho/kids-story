//
//  StoryIdeaViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-04-09.
//

import FirebaseFirestore
import SwiftUICore

enum CategoryName: String {
    case friendship
    case country
    case motivation
    case biography
    case adventure
    case hardwork
    case scienceFiction
    
    var displayName: String {
        switch self {
        case .friendship: return "Friendship & Kindness"
        case .country:    return "Countries & Cities"
        case .motivation: return "Inspiration & Motivation"
        case .biography:  return "Biographies"
        case .adventure:  return "Adventure & Exploration"
        case .hardwork:   return "Perseverance & Hard Work"
        case .scienceFiction: return "Science Fiction"
        }
    }
}

struct StoryCategory: Identifiable {
    var id: String
    var name: CategoryName
    var ideas: [String]
}

class StoryIdeaViewModel: ObservableObject {
    
    @Published var storyIdeaCategories: [StoryCategory] = []
    @Published var errorMessage: String?
    
    private let db = Firestore.firestore()    
    
    func fetchStoryCategories() {
        db.collection("story_ideas")
            .getDocuments { snapshot, error in
                if let error = error {
                    self.errorMessage = "Error: \(error.localizedDescription)"
                    return
                }
                guard let docs = snapshot?.documents, !docs.isEmpty else {
                    self.errorMessage = "Sorry, something went wrong. Please try again later."
                    return
                }
                
                let categories: [StoryCategory] = docs.compactMap { doc in
                    let data  = doc.data()
                    let ideas = data["ideas"] as? [String] ?? []
                    
                    // read the raw string from Firestore, then map it to our enum
                    let rawName = data["name"] as? String ?? ""
                    guard let catName = CategoryName(rawValue: rawName) else {
                        // unknown category — skip it
                        return nil
                    }
                    
                    return StoryCategory(
                        id: doc.documentID,
                        name: catName,
                        ideas: ideas
                    )
                }
                
                DispatchQueue.main.async {
                    self.storyIdeaCategories = categories
                }
            }
    }
    
}
