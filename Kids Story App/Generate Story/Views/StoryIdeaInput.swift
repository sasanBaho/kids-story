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
            Text("Idea of the story!")
                .font(.ArialRoundedBold(size: 22))
                .foregroundColor(.mainDarkGrey)
                .padding(.leading, 22)
            
            ZStack(alignment: .topLeading) {
                TextEditor(text: $storyGenerator.storyDescription)
                    .foregroundColor(.black.opacity(0.8))
                    .font(.ArialRoundedBold(size: 16))
                    .frame(height: 100)
                    .cornerRadius(12)
                    .autocorrectionDisabled(true)
                    .padding(.leading, 5)
                    .focused($isTextEditorFocused)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.mainDarkBlue, lineWidth: 1.5)
                    )

                // Placeholder text
                if storyGenerator.storyDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("e.g., A brave girl exploring a magical forest")
                        .font(.ArialRoundedBold(size: 14))
                        .foregroundColor(.gray.opacity(0.4))
                        .padding(.top, 8)
                        .padding(.leading, 8)
                        .onTapGesture {
                            isTextEditorFocused = true
                        }
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
    }
}
