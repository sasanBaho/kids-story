//
//  StoryDescrptionFields.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-06.
//

import SwiftUI

struct StoryDescrptionFields: View {
    @ObservedObject var storyGenerator: StoryGenerator
    
    var body: some View {
        VStack {
            TextField("Story Description", text: $storyGenerator.storyDescription)
                .frame(height: 140)
                .font(.system(size: 14))
                .padding(.leading)
                .foregroundStyle(.primary)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(.mainDarkGreen).opacity(0.2))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(.mainDarkGreen), lineWidth: 1)
                )
                .autocorrectionDisabled()
            
            HStack {
                Text("length:").font(.callout)
                    .font(.custom("Arial Rounded MT Bold", size: 22))
                    .foregroundStyle(Color(.mainOrange))
                
                CustomSegmentedPicker(selection: $storyGenerator.storyLength, items: StoryLength.allCases) { length in
                    Text(length.rawValue)
                        .font(.custom("Arial Rounded MT Bold", size: 16))
                }
                .padding(.vertical, 25)

                Text("minutes").font(.callout)
                    .font(.custom("Arial Rounded MT Bold", size: 22))
                    .foregroundStyle(Color(.mainOrange))
            }
            
            Picker("Language", selection: $storyGenerator.language) {
                ForEach(Language.allCases, id: \.self) { language in
                    Text(language.displayName).tag(language)
                        .foregroundStyle(Color.mainDarkGreen)
                }
            }
            .tint(Color.mainDarkGreen)
            .pickerStyle(.menu)
            .padding(.vertical, 8)
        }
    }
}
