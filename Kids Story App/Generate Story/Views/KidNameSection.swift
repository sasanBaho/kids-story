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
                Text("Your Kid's Name:")
                    .font(.ArialRoundedBold(size: 17))
                    .foregroundColor(.mainDarkGrey)
                
                Spacer()
                
                TextField("Enter your child's name(s)", text: $storyGenerator.kidsName)
                    .font(.ArialRoundedBold(size: 14))
                    .frame(height: 40)
                    .padding(.horizontal, 5)
                    .foregroundStyle(.mainDarkBlue)
                    .background(Color.white.opacity(0))
                    .cornerRadius(18)
                    .disabled(!storyGenerator.useKidsName)
                    .overlay(
                        Rectangle()
                            .frame(height: 1)
                            .background(.white)
                            .border(.mainDarkBlue)
                            .padding(.top, 38),
                        alignment: .bottom
                    )
                    .opacity(storyGenerator.useKidsName ? 1 : 0.3)
            }
            .padding(.horizontal)
            
            Toggle(isOn: $storyGenerator.useKidsName) {
            }
            .toggleStyle(CustomToggleStyle(isOn: $storyGenerator.useKidsName, text: Text("Make my child the hero of the story!")))
            .padding(.horizontal)
        }
    }
}
