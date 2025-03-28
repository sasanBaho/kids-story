//
//  OpenAIVoice.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-18.
//

enum OpenAIVoice: String, CaseIterable {
    case alloy = "alloy"
    case echo = "echo"
    case fable = "fable"
    case onyx = "onyx"
    case nova = "nova"
    case shimmer = "shimmer"

    var displayName: String {
        switch self {
        case .alloy: return "Alloy"
        case .echo: return "Echo"
        case .fable: return "Fable"
        case .onyx: return "Onyx"
        case .nova: return "Nova"
        case .shimmer: return "Shimmer"
        }
    }
}

