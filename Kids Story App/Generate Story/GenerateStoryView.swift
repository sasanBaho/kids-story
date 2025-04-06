//
//  GenerateStoryView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-09.
//
import SwiftUI

struct GenerateStoryView: View {
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var showStoryView = false
    
    @StateObject var viewModel = GenerateStoryViewModel()
    @StateObject private var storyGenerator = StoryGenerator()
    
    var body: some View {
        VStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Spacer()
                    
                    KidNameSection(storyGenerator: storyGenerator)
                    
                    AgeSelectionSection(storyGenerator: storyGenerator)
                    
                    StoryIdeaInput(storyGenerator: storyGenerator)
                    
                    StoryTimeSelector(storyGenerator: storyGenerator)
                    
                    StoryLanguageSelector(storyGenerator: storyGenerator)
                    
                    RoundedButton(
                        title: "Create My Story!",
                        icon: "book.pages.fill",
                        backgroundColor: .mainDarkBlue,
                        shadowColor: .mainGreen,
                        textColor: .white
                    ) {
                        viewModel.sendStoryPromptToOpenAI(prompt: storyGenerator.prompt, storyLanguage: storyGenerator.language.displayName, storyDescription: storyGenerator.storyDescription)
                        showStoryView = true
                    }
                    .padding(.horizontal, 10)
                    .padding(.top)
                    .zIndex(100)
                    
                    Image("boy-reading-book")
                        .resizable()
                        .scaledToFill()
                        .rotationEffect(Angle(degrees: -10))
                        .offset(x: -40, y: -10)
                        .frame(width: 220)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
        .background(.mainLightBlue)
        .alert(isPresented: $showErrorAlert) {
            Alert(title: Text("Error"), message: Text(errorMessage), dismissButton: .default(Text("OK")))
        }
        .onReceive(viewModel.errorPublisher) { error in
            errorMessage = error.localizedDescription
            showErrorAlert = true
        }
        .sheet(isPresented: $showStoryView) {
            ReadStoryView(storyTitle: viewModel.storyTitle, storyText: viewModel.storyText, storyId: viewModel.storyId)
                .presentationDetents([.fraction(1.0)])
                .presentationDragIndicator(.visible)
        }
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}

#Preview {
    GenerateStoryView()
}
