//
//  KidNameSection.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-14.
//

import SwiftUI

struct KidNameSection: View {
    @ObservedObject var storyGenerator: StoryGenerator
    
    var body: some View {
        VStack {
            HStack {
                Text(NSLocalizedString("kids_name_2", comment: ""))
                    .font(.ArialRoundedBold(size: 17))
                    .foregroundStyle(.mainDarkGrey)
                    .lineLimit(2)
                
                Spacer()
                
                TextField(NSLocalizedString("enter_kids_name", comment: ""), text: $storyGenerator.kidsName)
                    .font(.ArialRoundedBold(size: 14))
                    .frame(height: 40)
                    .padding(.horizontal, 5)
                    .foregroundStyle(.mainBlue)
                    .background(Color.mainWhite.opacity(0))
                    .cornerRadius(18)
                    .disabled(!storyGenerator.useKidsName)
                    .overlay(
                        Rectangle()
                            .frame(height: 1)
                            .background(.mainWhite)
                            .border(.mainBlue)
                            .padding(.top, 38),
                        alignment: .bottom
                    )
                    .opacity(storyGenerator.useKidsName ? 1 : 0.3)
            }
            .padding(.horizontal)
            
            Toggle(isOn: $storyGenerator.useKidsName) {
            }
            .toggleStyle(CustomToggleStyle(isOn: $storyGenerator.useKidsName, text: Text(NSLocalizedString("make_hero", comment: ""))))
            .padding(.horizontal)
        }
    }
}
