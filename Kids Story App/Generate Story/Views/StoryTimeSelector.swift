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
            Text("Story time:")
                .font(.custom("Arial Rounded MT Bold", size: 16))
                .foregroundColor(.mainDarkBlue)
                .frame(minWidth:115, alignment: .leading)
            
            Spacer()
            
            ForEach(StoryTime.allCases, id: \.self) { time in
                let isSelected = storyGenerator.storyTime == time
                
                Text(time.rawValue)
                    .font(.custom("Arial Rounded MT Bold", size: 16))
                    .padding(6)
                    .frame(maxWidth: .infinity)
                    .background(isSelected ? Color.mainGreen : Color.mainGreen.opacity(0.3))
                    .foregroundStyle(isSelected ? Color.black.opacity(0.8) : Color.black.opacity(0.8))
                    .cornerRadius(8)
                    .onTapGesture {
                        storyGenerator.storyTime = time
                    }
            }
        }
        .padding(.horizontal)
    }
}
