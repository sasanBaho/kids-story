import SwiftUI
import FirebaseFirestore

enum CategoryName: String {
    case general, funny, friendship, country, motivation, biography, adventure, hardwork, scienceFiction

    var displayName: String {
        switch self {
        case .friendship:      return NSLocalizedString("friendship_kindness", comment: "")
        case .country:         return NSLocalizedString("countries_cities",   comment: "")
        case .motivation:      return NSLocalizedString("inspiration_motivation", comment: "")
        case .biography:       return NSLocalizedString("biographies",        comment: "")
        case .adventure:       return NSLocalizedString("adventure_exploration", comment: "")
        case .hardwork:        return NSLocalizedString("perseverance_hard_work", comment: "")
        case .scienceFiction:  return NSLocalizedString("science_fiction",    comment: "")
        case .funny:           return NSLocalizedString("funny",              comment: "")
        case .general:         return NSLocalizedString("general",            comment: "")
        }
    }
}

// MARK: - Localized idea

struct LocalizedIdea: Identifiable {
    let id = UUID().uuidString
    let en: String
    let fr: String?
    let de: String?
    let es: String?

    func text(for languageCode: String) -> String {
        switch languageCode {
        case "fr": return fr ?? en
        case "de": return de ?? en
        case "es": return es ?? en
        default:   return en
        }
    }
}

// MARK: - Category

struct StoryCategory: Identifiable {
    var id: String
    var name: CategoryName
    var ideas: [LocalizedIdea]

    /// Convenience for UI: ideas already flattened to the current app language.
    func displayIdeas(
        lang: String = {
            if let code = Locale.preferredLanguages.first {
                return String(code.prefix(2))
            } else {
                return "en"
            }
        }()
    ) -> [String] {
        ideas.map { $0.text(for: lang) }
    }
}

// MARK: - ViewModel

final class StoryIdeaViewModel: ObservableObject {
    @Published var storyIdeaCategories: [StoryCategory] = []
    @Published var errorMessage: String?
    @Published var hasFetchedCategories = false

    private let db = Firestore.firestore()

    func fetchStoryCategories() async {
        do {
            let snapshot = try await db.collection("story_ideas").getDocuments()
            guard !snapshot.documents.isEmpty else {
                await MainActor.run {
                    self.errorMessage = NSLocalizedString("sorry_message", comment: "")
                }
                return
            }

            let categories: [StoryCategory] = snapshot.documents.compactMap { doc in
                let data = doc.data()

                // name -> CategoryName
                guard let rawName = data["name"] as? String,
                      let catName = CategoryName(rawValue: rawName) else { return nil }

                // ideas can be [[String: Any]] (new) OR [String] (legacy)
                var localizedIdeas: [LocalizedIdea] = []

                if let arr = data["ideas"] as? [[String: Any]] {
                    localizedIdeas = arr.compactMap { item in
                        let en = item["en"] as? String
                        let fr = item["fr"] as? String
                        let de = item["de"] as? String
                        let es = item["es"] as? String
                        guard let enText = en, !enText.isEmpty else { return nil }
                        return LocalizedIdea(en: enText, fr: fr, de: de, es: es)
                    }
                } else if let arr = data["ideas"] as? [String] {
                    // backward compatibility: treat every string as 'en'
                    localizedIdeas = arr.map { LocalizedIdea(en: $0, fr: nil, de: nil, es: nil) }
                }

                return StoryCategory(id: doc.documentID, name: catName, ideas: localizedIdeas)
            }

            await MainActor.run {
                self.storyIdeaCategories = categories
                self.hasFetchedCategories = true
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = "Error: \(error.localizedDescription)"
            }
        }
    }
}
