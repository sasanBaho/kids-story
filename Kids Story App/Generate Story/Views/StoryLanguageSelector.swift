//
//  StoryLanguageSelector.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-15.
//

import SwiftUI

struct StoryLanguageSelector: View {
    @ObservedObject var storyGenerator: StoryGenerator
    
    var body: some View {
        HStack {
            Text(NSLocalizedString("story_language", comment: ""))
                .font(.ArialRoundedBold(size: 16))
                .foregroundStyle(.mainDarkGrey)
            
            Spacer()
            
            Menu {
                ForEach(Language.allCases, id: \.self) { language in
                    Button(action: {
                        storyGenerator.language = language
                    }) {
                        Text(language.displayName)
                            .font(.ArialRoundedBold(size: 16))
                    }
                }
            } label: {
                HStack {
                    Text(storyGenerator.language.displayName)
                        .font(.ArialRoundedBold(size: 16))
                        .foregroundStyle(.mainBlue)
                    Image(systemName: "chevron.down")
                        .foregroundStyle(.mainBlue)
                        .font(.ArialRoundedBold(size: 20))
                }
                .cornerRadius(8)
            }
        }
        .padding(.bottom, 25)
    }
}
