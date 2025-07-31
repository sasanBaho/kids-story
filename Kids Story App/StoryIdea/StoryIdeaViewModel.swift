//
//  StoryIdeaViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-04-09.
//

import FirebaseFirestore
import SwiftUICore

enum CategoryName: String {
    case general
    case funny
    case friendship
    case country
    case motivation
    case biography
    case adventure
    case hardwork
    case scienceFiction
    
    var displayName: String {
        switch self {
        case .friendship: return NSLocalizedString("friendship_kindness", comment: "")
        case .country: return NSLocalizedString("countries_cities", comment: "")
        case .motivation: return NSLocalizedString("inspiration_motivation", comment: "")
        case .biography: return NSLocalizedString("biographies", comment: "")
        case .adventure: return NSLocalizedString("adventure_exploration", comment: "")
        case .hardwork: return NSLocalizedString("perseverance_hard_work", comment: "")
        case .scienceFiction: return NSLocalizedString("science_fiction", comment: "")
        case .funny: return NSLocalizedString("funny", comment: "")
        case .general: return NSLocalizedString("general", comment: "")
        }
    }
}

struct StoryCategory: Identifiable {
    var id: String
    var name: CategoryName
    var ideas: [String]
}

class StoryIdeaViewModel: ObservableObject {
    
    // MARK: - Published properties
    @Published var storyIdeaCategories: [StoryCategory] = []
    @Published var errorMessage: String?
    @Published var hasFetchedCategories: Bool = false
    
    private let db = Firestore.firestore()
    
    func fetchStoryCategories() async {
        do {
            let snapshot = try await db.collection("story_ideas").getDocuments()
            
            guard !snapshot.documents.isEmpty else {
                self.errorMessage = NSLocalizedString("sorry_message", comment: "")
                return
            }

            let categories: [StoryCategory] = snapshot.documents.compactMap { doc in
                let data = doc.data()
                let ideas = data["ideas"] as? [String] ?? []

                let rawName = data["name"] as? String ?? ""
                guard let catName = CategoryName(rawValue: rawName) else {
                    return nil
                }

                return StoryCategory(
                    id: doc.documentID,
                    name: catName,
                    ideas: ideas
                )
            }
            await MainActor.run {
                self.storyIdeaCategories = categories
                self.hasFetchedCategories = true
            }
        } catch {
            self.errorMessage = "Error: \(error.localizedDescription)"
        }
    }

}
