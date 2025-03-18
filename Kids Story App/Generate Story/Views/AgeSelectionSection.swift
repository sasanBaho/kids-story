//
//  AgeSelectionSection.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-14.
//

import SwiftUI

struct AgeSelectionSection: View {
    @ObservedObject var storyGenerator: StoryGenerator
    
    var body: some View {
        HStack {
            Text("Your kid’s age:")
                .font(.custom("Arial Rounded MT Bold", size: 16))
                .foregroundColor(.mainDarkBlue)
                .frame(minWidth:115, alignment: .leading)
            
            Spacer()
            
            ForEach(AgeRange.allCases, id: \.self) { age in
                let isSelected = storyGenerator.kidsAge == age
                
                Text(age.rawValue)
                    .font(.custom("Arial Rounded MT Bold", size: 16))
                    .padding(6)
                    .frame(maxWidth: .infinity)
                    .background(isSelected ? Color.mainGreen : Color.mainGreen.opacity(0.3))
                    .foregroundStyle(Color.black.opacity(0.8))
                    .cornerRadius(8)
                    .onTapGesture {
                        storyGenerator.kidsAge = age
                    }
            }
        }
        .padding(.horizontal)
    }
}
