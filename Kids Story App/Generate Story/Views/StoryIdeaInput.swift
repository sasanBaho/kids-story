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
    @Binding var selectedTab: Int
    
    @State private var animate = false
    
    var body: some View {
        let validation = storyGenerator.storyDescriptionValidation
        
        VStack(alignment: .leading) {
            HStack (alignment: .bottom){
                
                Text(NSLocalizedString("enter_you_idea", comment: ""))
                    .font(.ArialRoundedBold(size: 20))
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
                    .foregroundStyle(.mainBlack.opacity(0.7))
                    .font(.ArialRoundedBold(size: 16))
                    .frame(height: 150)
                    .autocorrectionDisabled(true)
                    .padding(.leading, 5)
                    .padding(.bottom, 10)
                    .focused($isTextEditorFocused)
                    .background(.mainWhite)
                    .cornerRadius(12)
                    .overlay(
                        Button(action: {
                            selectedTab = 2
                        }, label: {
                            Text(NSLocalizedString("get_story_idea", comment: ""))
                                .font(.ArialRoundedBold(size:12))
                                .foregroundStyle(.mainBlack.opacity(0.7))
                                .frame(minHeight: 30)
                                .padding(.horizontal, 10)
                                .background(.mainYellow.opacity(0.5))
                                .cornerRadius(8)
                        })
                        .padding([.bottom, .trailing], 5),
                        alignment: .bottomTrailing
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.mainDarkGrey.opacity(0.7), lineWidth: 1.5)
                    )
                    .opacity(animate ? 1 : 0)
                    
                
                // Placeholder text
                if storyGenerator.storyDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(NSLocalizedString("e_g_brave", comment: ""))
                        .font(.ArialRoundedBold(size: 14))
                        .background(.clear)
                        .foregroundStyle(.gray.opacity(0.4))
                        .padding(.top, 8)
                        .padding(.leading, 8)
                        .onTapGesture {
                            isTextEditorFocused = true
                        }
                }
            }
            if !validation.isValid {
                Text(validation.errorMessage ?? "")
                    .foregroundColor(.red)
                    .font(.caption)
                    .padding(.top, 4)
            }
        }
        .padding(.bottom)
    }
}
