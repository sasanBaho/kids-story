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
        var finalPrompt: String
        
        switch categoryName {
        case .biography:
            finalPrompt = biographyPrompt()
        case .country:
            finalPrompt = cityPrompt()
        default:
            finalPrompt = prompt
        }
        
        return finalPrompt
    }

    private var prompt: String {
        let storyTitle = "Make title in this format: 'Title: The title of story'."
        var basePrompt = "Generate a story. \(storyTitle)"
        
        basePrompt += "Check the \(storyDescription) and make sure it is appropriate for children.\n\n"
        basePrompt += "If  \(storyDescription) contains any item of \(rule.bannedWords) in any language, the story will not be generated."
        
        if useKidsName && !kidsName.isEmpty {
            basePrompt += "For a child named \(kidsName), "
        }

        basePrompt += "Age range: \(kidsAge.rawValue) but don't mention age if it is not in the story description."
        basePrompt += "Story length: \(storyTime.rawValue) paragraphs. "
        basePrompt += "Language: \(language.rawValue). "

        if !storyDescription.isEmpty {
            basePrompt += "Story theme: \(storyDescription)."
        } else {
            basePrompt += "Use a general children's story theme."
        }
        
        basePrompt += "Ensure the response format is:\n\nTitle: [Story Title]\n\n[Story Content]"
        
        return basePrompt
    }
    
    private func biographyPrompt() -> String {
        let titleInstruction = "Make the title line look like:\n\nTitle: Biography of \(storyDescription)\n\n"
        
        var p = "Check the \(storyDescription) and make sure it is appropriate for children.\n\n"
        p += "If  \(storyDescription) contains any item of \(rule.bannedWords) in any language, the story will not be generated."
        
        p += "Write a clear, kid-friendly biography of \(storyDescription). \(titleInstruction)"
        
        p += "Age range: \(kidsAge.rawValue). "
        p += "Length: \(storyTime.rawValue) paragraphs. "
        p += "Language: \(language.rawValue). "
        
        p += "Include simple explanations of their early life, key achievements, and invention or success. "
        p += "Ensure the response is exactly formatted as:\n\nTitle: [Biography Title]\n\n[Biography Text]"
        return p
    }
    
    private func cityPrompt() -> String {
        let titleInstruction = "Make the title line look like:\n\nTitle: \(storyDescription)\n\n"
        
        var p = "Check the \(storyDescription) and make sure it is appropriate for children.\n\n"
        p += "If  \(storyDescription) contains any item of \(rule.bannedWords) in any language, the story will not be generated."
        
        p += "Write a clear, kid-friendly biography of \(storyDescription). \(titleInstruction)"

        p += "Age range: \(kidsAge.rawValue). "
        p += "Length: \(storyTime.rawValue) paragraphs. "
        p += "Language: \(language.rawValue). "
        
        p += "Include top tourist spots, famous foods or festivals. "
        p += "Ensure the response is exactly formatted as:\n\nTitle: [Guide Title]\n\n[Guide Text]"
        return p
    }
}
