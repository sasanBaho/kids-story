//
//  KidsInfoFields.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-06.
//

import SwiftUI

struct KidsInfoFields: View {
    @ObservedObject var storyGenerator: StoryGenerator
    
    var body: some View {
        ZStack(alignment: .leading) {
            if storyGenerator.kidsName.isEmpty {
                // Placeholder text
                Text("Kids name")
                    .font(.custom("Arial Rounded MT Bold", size: 22))
                    .foregroundColor(.mainOrange.opacity(0.3))
                    .padding(.leading)
            }
            
            TextField("", text: $storyGenerator.kidsName)
                .frame(height: 40)
                .font(.custom("Arial Rounded MT Bold", size: 22))
                .padding(.leading)
                .foregroundStyle(Color(.mainOrange))
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(.mainDarkGreen).opacity(0.2))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(.mainDarkGreen), lineWidth: 1)
                )
                .autocorrectionDisabled()
                .opacity(storyGenerator.useKidsName ? 1 : 0.5)
                .disabled(!storyGenerator.useKidsName)
            
        }
        
        Toggle(isOn: $storyGenerator.useKidsName) {
        }
        .toggleStyle(CustomToggleStyle(isOn: $storyGenerator.useKidsName))
        .padding(.vertical, 10)
        
        HStack {
            Text("Age:")
                .font(.custom("Arial Rounded MT Bold", size: 16))
                .foregroundStyle(Color(.mainOrange))
            
            Spacer()
            
            CustomSegmentedPicker(selection: $storyGenerator.kidsAge, items: AgeRange.allCases) { age in
                Text(age.rawValue)
                    .font(.custom("Arial Rounded MT Bold", size: 16))
            }
            .padding(.vertical, 25)
        }
    }
}
