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
            Text(NSLocalizedString("s_age", comment: ""))
                .font(.ArialRoundedBold(size: 16))
                .foregroundStyle(.mainDarkGrey)
                .frame(minWidth:115, alignment: .leading)
            
            Spacer()
            
            ForEach(AgeRange.allCases, id: \.self) { age in
                let isSelected = storyGenerator.kidsAge == age
                
                Text(age.rawValue)
                    .font(.ArialRoundedBold(size: 16))
                    .padding(6)
                    .frame(maxWidth: .infinity)
                    .background(isSelected ? Color.mainBlue : Color.mainLightGrey)
                    .foregroundStyle(Color.mainWhite)
                    .cornerRadius(18)
                    .onTapGesture {
                        storyGenerator.kidsAge = age
                    }
            }
        }
        .padding(.horizontal)
    }
}
