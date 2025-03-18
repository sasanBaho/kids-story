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
                .font(.custom("Arial Rounded MT Bold", size: 16))
                .foregroundColor(.mainDarkBlue)
            
            Spacer()
            
            Menu {
                ForEach(Language.allCases, id: \.self) { language in
                    Button(action: {
                        storyGenerator.language = language
                    }) {
                        Text(language.displayName)
                            .font(.custom("Arial Rounded MT Bold", size: 16))
                    }
                }
            } label: {
                HStack {
                    Text(storyGenerator.language.displayName)
                        .font(.custom("Arial Rounded MT Bold", size: 16))
                        .foregroundColor(Color.black.opacity(0.8))
                    Image(systemName: "chevron.down")
                        .foregroundColor(Color.black.opacity(0.8))
                        .font(.custom("Arial Rounded MT Bold", size: 20))
                }
                .cornerRadius(8)
            }
        }
        .padding(.vertical, 15)
        .padding(.horizontal)
    }
}
