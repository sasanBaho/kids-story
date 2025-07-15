//
//  KidSafeContentRule.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-14.
//

import Foundation

protocol ValidationRule {
    func validate(_ text: String) -> Bool
    var errorMessage: String { get }
}

struct KidSafeContentRule: ValidationRule {
    let bannedWords = [
        "sex", "nude", "naked", "porn", "xxx", "erotic", "fetish",
        "drug", "drugs", "cocaine", "weed", "marijuana", "heroin", "meth", "lsd", "ecstasy", "opioid",
        "violence", "violent", "murder", "kill", "suicide", "blood", "gore", "rape", "abuse", "terror",
        "bomb", "gun", "weapon", "knife", "shoot", "stab",
        "racist", "racism", "homophobic", "transphobic", "hate", "hateful",
        "slut", "whore", "bitch", "bastard", "damn", "fuck", "shit", "asshole", "dick", "cock", "pussy",
        "strip", "escort", "prostitute", "incest", "bestiality", "hell", "crap", "masturbation", "orgasm",
        "pornography", "dildo", "anal", "vagina", "penis","torture", "rape"
    ]
    
    var errorMessage: String {
        "Story request contains inappropriate content for kids."
    }
    
    func validate(_ text: String) -> Bool {
        let lowercased = text.lowercased()
        return !bannedWords.contains { lowercased.contains($0) }
    }
}
