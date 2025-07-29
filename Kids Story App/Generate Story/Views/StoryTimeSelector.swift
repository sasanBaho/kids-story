//
//  StoryTimeSelector.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-15.
//

import SwiftUI

struct StoryTimeSelector: View {
    @ObservedObject var storyGenerator: StoryGenerator
    
    var body: some View {
        HStack {
            Text(NSLocalizedString("story_length", comment: ""))
                .font(.ArialRoundedBold(size: 16))
                .foregroundStyle(.mainDarkGrey)
                .frame(minWidth:115, alignment: .leading)
            
            Spacer()
            
            ForEach(StoryTime.allCases, id: \.self) { time in
                let isSelected = storyGenerator.storyTime == time
                
                Text(time.displayName)
                    .font(.ArialRoundedBold(size: 16))
                    .padding(6)
                    .frame(maxWidth: .infinity)
                    .background(isSelected ? Color.mainBlue : Color.mainLightGrey)
                    .foregroundStyle(Color.mainWhite)
                    .cornerRadius(18)
                    .onTapGesture {
                        storyGenerator.storyTime = time
                    }
            }
        }
        .padding(.bottom)
    }
}
