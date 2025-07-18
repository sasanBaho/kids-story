//
//  StoryIdeaViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-04-09.
//

import FirebaseFirestore
import SwiftUICore
import Combine

enum CategoryName: String {
    case general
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
        case .general: return "General"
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

    @Published var searchText = ""
    @Published var results: [String] = []
    
    private var cancellables = Set<AnyCancellable>()
    private let db = Firestore.firestore()
    
    init() {
        bindSearch()
    }
    
    func fetchStoryCategories() async {
        do {
            let snapshot = try await db.collection("story_ideas").getDocuments()
            
            guard !snapshot.documents.isEmpty else {
                self.errorMessage = "Sorry, something went wrong. Please try again later."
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
    
    // MARK: - Search binding
        private func bindSearch() {
            $searchText
                .debounce(for: .milliseconds(400), scheduler: RunLoop.main)
                .removeDuplicates()
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
                .flatMap { [weak self] query in
                    self?.searchIdeasPublisher(for: query) ?? Just([]).eraseToAnyPublisher()
                }
                .receive(on: RunLoop.main)
                .sink { [weak self] found in
                    self?.results = found
                }
                .store(in: &cancellables)
        }
    
    // MARK: - Combine-based search publisher
        private func searchIdeasPublisher(for query: String) -> AnyPublisher<[String], Never> {
            let allIdeas = storyIdeaCategories.flatMap { $0.ideas }
            let matches = allIdeas.filter {
                $0.lowercased().contains(query.lowercased())
            }
            return Just(matches)
                .delay(for: .milliseconds(300), scheduler: RunLoop.main) // simulate slight delay
                .eraseToAnyPublisher()
        }

}
