//
//  StoryGenerator.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-04.
//
import SwiftUI
import Foundation // Needed for String.isEmpty

enum AgeRange: String, CaseIterable {
    case fourToSix = "4-6"
    case sevenToNine = "7-9"
    case tenToTwelve = "10-12"
}

enum StoryLength: String, CaseIterable {
    case ThreeToFive = "3-5"
    case sixToNine = "6-9"
    case nineToTwelve = "9-12"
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
        case .english: return "English"
        case .french: return "French"
        case .spanish: return "Spanish"
        case .german: return "German"
        case .chinese: return "Chinese"
        case .hindi: return "Hindi"
        case .arabic: return "Arabic"
        case .bengali: return "Bengali"
        case .portuguese: return "Portuguese"
        case .russian: return "Russian"
        case .japanese: return "Japanese"
        case .punjabi: return "Punjabi"
        case .javanese: return "Javanese"
        case .malay: return "Malay"
        case .telugu: return "Telugu"
        case .vietnamese: return "Vietnamese"
        case .korean: return "Korean"
        case .marathi: return "Marathi"
        case .tamil: return "Tamil"
        case .urdu: return "Urdu"
        }
    }
}

class StoryGenerator: ObservableObject {
    @Published var kidsName: String = ""
    @Published var useKidsName: Bool = true
    @Published var kidsAge: AgeRange = .fourToSix
    @Published var storyLength: StoryLength = .ThreeToFive
    @Published var language: Language = .english
    @Published var storyDescription: String = ""

    var prompt: String {
        var basePrompt = "Generate a story. "

        if useKidsName && !kidsName.isEmpty {
            basePrompt += "For a child named \(kidsName), "
        }

        basePrompt += "Age range: \(kidsAge.rawValue). "
        basePrompt += "Story length: \(storyLength) paragraphs. "
        basePrompt += "Language: \(language.rawValue). "

        if !storyDescription.isEmpty {
            basePrompt += "Story theme: \(storyDescription)."
        } else {
            basePrompt += "Use a general children's story theme."
        }

        return basePrompt
    }
}
