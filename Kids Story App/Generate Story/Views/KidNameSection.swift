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
                    .font(.custom("Arial Rounded MT Bold", size: 17))
                    .foregroundColor(.mainDarkBlue)
                
                Spacer()
                
                TextField("Enter your child's name(s)", text: $storyGenerator.kidsName)
                    .font(.custom("Arial Rounded MT Bold", size: 14))
                    .frame(height: 40)
                    .padding(.horizontal, 5)
                    .foregroundStyle(Color.black.opacity(0.8))
                    .background(Color.white.opacity(0))
                    .cornerRadius(8)
                    .disabled(!storyGenerator.useKidsName)
                    .overlay(
                        Rectangle()
                            .frame(height: 1)
                            .background(.white)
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

#Preview {
    GenerateStoryView()
}
