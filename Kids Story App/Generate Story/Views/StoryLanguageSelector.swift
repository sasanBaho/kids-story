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
            Text("Story language:")
                .font(.ArialRoundedBold(size: 16))
                .foregroundColor(.mainDarkGrey)
            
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
                        .foregroundColor(.mainDarkBlue)
                    Image(systemName: "chevron.down")
                        .foregroundColor(.mainDarkBlue)
                        .font(.ArialRoundedBold(size: 20))
                }
                .cornerRadius(8)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal)
    }
}
