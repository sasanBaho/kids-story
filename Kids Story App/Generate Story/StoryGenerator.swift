//
//  StoryGenerator.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-04.
//
import SwiftUI
import Foundation

enum AgeRange: String, CaseIterable {
    case twoToFive = "2-5"
    case sixToNine = "6-9"
    case tenToTwelve = "10-12"
}

enum StoryTime: String, CaseIterable {
    case ThreeToFive = "5"
    case sixToEight = "8"
    case nineToTwelve = "10"
    
    var displayName: String {
        switch self {
        case .ThreeToFive: return "3-5"
        case .sixToEight: return "6-8"
        case .nineToTwelve: return "9-12"
        }
    }
}

enum Language: String, CaseIterable, Identifiable {
    case english = "en"
    case french = "fr"
    case spanish = "es"
    case german = "de"
    case chinese = "zh"
    case hindi = "hi"
    case arabic = "ar"
    case bengali = "bn"
    case portuguese = "pt"
    case russian = "ru"
    case japanese = "ja"
    case farsi = "fa"
    case punjabi = "pa"
    case javanese = "jv"
    case malay = "ms"
    case telugu = "te"
    case vietnamese = "vi"
    case korean = "ko"
    case marathi = "mr"
    case tamil = "ta"
    case urdu = "ur"

    var id: String { rawValue } // Conform to Identifiable

    var displayName: String {
        switch self {
        case .english:     return "English"
        case .french:      return "Français"
        case .spanish:     return "Español"
        case .german:      return "Deutsch"
        case .chinese:     return "中文"
        case .hindi:       return "हिन्दी"
        case .arabic:      return "العربية"
        case .bengali:     return "বাংলা"
        case .portuguese:  return "Português"
        case .russian:     return "Русский"
        case .japanese:    return "日本語"
        case .farsi:       return "فارسی"
        case .punjabi:     return "ਪੰਜਾਬੀ"
        case .javanese:    return "ꦧꦱꦗꦮ"
        case .malay:       return "Bahasa Melayu"
        case .telugu:      return "తెలుగు"
        case .vietnamese:  return "Tiếng Việt"
        case .korean:      return "한국어"
        case .marathi:     return "मराठी"
        case .tamil:       return "தமிழ்"
        case .urdu:        return "اردو"
        }
    }

}

class StoryGenerator: ObservableObject {
    @Published var kidsName: String {
        didSet { UserDefaults.standard.set(kidsName, forKey: "kidsName") }
    }
    
    @Published var useKidsName: Bool {
        didSet { UserDefaults.standard.set(useKidsName, forKey: "useKidsName") }
    }
    
    @Published var kidsAge: AgeRange {
        didSet { UserDefaults.standard.set(kidsAge.rawValue, forKey: "kidsAge") }
    }
    
    @Published var storyTime: StoryTime {
        didSet { UserDefaults.standard.set(storyTime.rawValue, forKey: "storyTime") }
    }
    
    @Published var language: Language {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: "language") }
    }
    
    @Published var storyDescription: String = ""
    
    let rule = KidSafeContentRule()
    
    var storyDescriptionValidation: (isValid: Bool, errorMessage: String?) {
        if !rule.validate(storyDescription) {
            return (false, rule.errorMessage)
        }
        return (true, nil)
    }
    
    init() {
        self.kidsName = UserDefaults.standard.string(forKey: "kidsName") ?? ""
        self.useKidsName = UserDefaults.standard.bool(forKey: "useKidsName")
        self.kidsAge = AgeRange(rawValue: UserDefaults.standard.string(forKey: "kidsAge") ?? AgeRange.twoToFive.rawValue) ?? .twoToFive
        self.storyTime = StoryTime(rawValue: UserDefaults.standard.string(forKey: "storyTime") ?? StoryTime.ThreeToFive.rawValue) ?? .ThreeToFive
        self.language = Language(rawValue: UserDefaults.standard.string(forKey: "language") ?? Language.english.rawValue) ?? .english
    }
    
    func getPrompt(with categoryName: CategoryName) -> String {
        switch categoryName {
        case .biography:
            return biographyPrompt()
        case .country:
            return cityPrompt()
        case .funny:
            return funnyPrompt()
        default:
            return generalPrompt()
        }
    }
    
    private func generalPrompt() -> String {
        var basePrompt = "Generate a kids friendly story and \(titleLineInstruction())\n"
        
        basePrompt += commonSafetyInstructions()
        
        if useKidsName && !kidsName.isEmpty {
            basePrompt += "For a child named \(kidsName), "
        }
        
        basePrompt += sharedSettings(for: .general)
        
        if !storyDescription.isEmpty {
            basePrompt += "Story theme: \(storyDescription)."
        } else {
            basePrompt += "Use a general children's story theme."
        }
        
        basePrompt += outputFormatInstruction()
        return basePrompt
    }

    private func biographyPrompt() -> String {
        var p = commonSafetyInstructions()
        p += "Write a clear, kid-friendly biography of \(storyDescription) and \(titleLineInstruction())"
        p += sharedSettings(for: .biography)
        p += "Include simple explanations of their early life, key achievements, and invention or success. "
        p += outputFormatInstruction()
        return p
    }

    private func cityPrompt() -> String {
        var p = commonSafetyInstructions()
        p += "Write a clear, kid-friendly description of \(storyDescription) and \(titleLineInstruction())"
        p += sharedSettings(for: .country)
        p += "Include top tourist spots, places to visit, famous foods or festivals. "
        p += outputFormatInstruction()
        return p
    }
    
    private func funnyPrompt() -> String {
        var p = commonSafetyInstructions()
        p += "Write a clear, kid-friendly description of \(storyDescription) and \(titleLineInstruction())"
        p += sharedSettings(for: .funny)
        if useKidsName && !kidsName.isEmpty {
            p += "For a child named \(kidsName), "
        }
        p += "Make a funny story about \(storyDescription). to make kids laugh and surprized."
        p += outputFormatInstruction()
        return p
    }
    
    // MARK: - Helper Methods
    
    private func commonSafetyInstructions() -> String {
        let preview = rule.bannedWords.prefix(10).joined(separator: ", ") + "..."
        return """
        Check the \(storyDescription) and make sure it is appropriate for children.
        If it contains any item like [\(preview)] or similar in any language, the story will not be generated.
        """
    }
    
    private func titleLineInstruction() -> String {
        return "Make the title in this format: [TITLE]"
    }
    
    private func sharedSettings(for category: CategoryName) -> String {
        var settings = ""
        settings += "Make it appropriate to age range: \(kidsAge.rawValue)"
        
        if category != .biography && category != .country {
            settings += " but don't mention age if it is not in the story description."
        }
        
        settings += ". Length: \(storyTime.rawValue) paragraphs. "
        settings += "Language: \(language.rawValue). "
        return settings
    }
    
    private func outputFormatInstruction() -> String {
        return """
        Ensure the response format is:

        [TITLE] The title of the story

        The full story starts here on the next line...
        """
    }

}
