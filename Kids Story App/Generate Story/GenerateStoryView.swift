//
//  GenerateStoryView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-09.
//
import SwiftUI

struct GenerateStoryView: View {
    var initialPrompt: String
    
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var showStoryView = false
    
    @StateObject var viewModel = GenerateStoryViewModel()
    @StateObject private var storyGenerator = StoryGenerator()
    
    init(initialPrompt: String) {
        self.initialPrompt = initialPrompt
        let generator = StoryGenerator()
        generator.storyDescription = initialPrompt
        _storyGenerator = StateObject(wrappedValue: generator)
    }
    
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
                    
                    // Loading State
                    if viewModel.isLoading {
                        VStack {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .mainGreen))
                                .scaleEffect(1.5)
                            Text("Creating your story...")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .padding(.top, 8)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                    } else {
                        RoundedButton(
                            title: "Create My Story!",
                            icon: "book.pages.fill",
                            backgroundColor: .mainDarkBlue,
                            shadowColor: .mainGreen,
                            textColor: .white
                        ) {
                            Task {
                                await viewModel.generateStory(
                                    prompt: storyGenerator.prompt,
                                    storyLanguage: storyGenerator.language.displayName
                                )
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.top)
                        .zIndex(100)
                    }
                    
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
        .sheet(isPresented: $viewModel.showReadingView) {
            if !viewModel.storyTitle.isEmpty && !viewModel.storyText.isEmpty {
                ReadStoryView(
                    storyId: "",
                    storyText: viewModel.storyText,
                    storyTitle: viewModel.storyTitle,
                    storyLanguage: storyGenerator.language.displayName,
                    storyDescription: storyGenerator.storyDescription,
                    isBookmark: false,
                    voice: viewModel.selectedVoice
                )
                .presentationDetents([.fraction(1.0)])
                .presentationDragIndicator(.visible)
            }
        }
        .onChange(of: viewModel.errorMessage) { newValue in
            if let error = newValue {
                errorMessage = error
                showErrorAlert = true
            }
        }
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}
