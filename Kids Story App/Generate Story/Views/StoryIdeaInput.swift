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
    
    @State private var animate = false
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack (alignment: .bottom){
                
                Text("Story idea!")
                    .font(.ArialRoundedBold(size: 20))
                    .fontWidth(.condensed)
                    .fontWeight(.regular)
                    .padding(.top, 5)
                    .foregroundStyle(.mainBlue)
                    .padding(.leading, animate ? 5 : -5)
                    .opacity(animate ? 1 : 0.2)
                    .onAppear {
                        withAnimation(.easeOut(duration: 1)) {
                            animate = true
                        }
                    }
                
                Spacer()
            }
            
            ZStack(alignment: .topLeading) {                
                TextEditor(text: $storyGenerator.storyDescription)
                    .foregroundStyle(.black.opacity(0.8))
                    .font(.ArialRoundedBold(size: 16))
                    .frame(height: 120)
                    .cornerRadius(12)
                    .autocorrectionDisabled(true)
                    .padding(.leading, 5)
                    .padding(.bottom, 10)
                    .focused($isTextEditorFocused)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.mainDarkGrey.opacity(0.8), lineWidth: 1.5)
                    )
                    .opacity(animate ? 1 : 0)

                // Placeholder text
                if storyGenerator.storyDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("e.g., A brave girl exploring a magical forest")
                        .font(.ArialRoundedBold(size: 14))
                        .foregroundStyle(.gray.opacity(0.4))
                        .padding(.top, 8)
                        .padding(.leading, 8)
                        .onTapGesture {
                            isTextEditorFocused = true
                        }
                }
            }
            .padding(.bottom)
        }
    }
}
