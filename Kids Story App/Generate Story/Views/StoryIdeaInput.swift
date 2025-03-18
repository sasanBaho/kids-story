//
//  StoryIdeaInput.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-14.
//

import SwiftUI

struct StoryIdeaInput: View {
    @ObservedObject var storyGenerator: StoryGenerator
    @FocusState private var isTextEditorFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Tell us an idea for the story!")
                .font(.custom("Arial Rounded MT Bold", size: 16))
                .foregroundColor(.mainDarkBlue)
                .padding(.horizontal)
            
            ZStack(alignment: .topLeading) {
                TextEditor(text: $storyGenerator.storyDescription)
                    .foregroundColor(.black.opacity(0.8))
                    .font(.custom("Arial Rounded MT Bold", size: 16))
                    .frame(height: 100)
                    .cornerRadius(7)
                    .autocorrectionDisabled(true)
                    .focused($isTextEditorFocused)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.mainDarkBlue, lineWidth: 1)
                    )
                    .padding(.horizontal)
                
                if storyGenerator.storyDescription.isEmpty {
                    Text("e.g., A brave girl exploring a magical forest")
                        .font(.custom("Arial Rounded MT Bold", size: 14))
                        .foregroundColor(.gray.opacity(0.4))
                        .padding(.top, 5)
                        .padding(.leading, 22)
                        .onTapGesture {
                            isTextEditorFocused = true
                        }
                }
            }
            .padding(.bottom)
        }
    }
}

#Preview {
    GenerateStoryView()
}
