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
    @State private var showKidInfoPopup = false
    @State private var showConfirmRandomStoryAlert = false
    
    @StateObject var viewModel = GenerateStoryViewModel()
    @StateObject private var storyGenerator = StoryGenerator()
    
    @AppStorage("hasLaunchedBefore") private var hasLaunchedBefore = false
    
    init(initialPrompt: String) {
        self.initialPrompt = initialPrompt
        let generator = StoryGenerator()
        generator.storyDescription = initialPrompt
        _storyGenerator = StateObject(wrappedValue: generator)
    }
    
    var body: some View {
        ZStack {
            // 1. Background tap area
            Color.clear
            // Makes the whole area tappable
                .contentShape(Rectangle())
                .onTapGesture {
                    viewModel.dismissKeyboard()
                }
            
            VStack(alignment: .leading, spacing: 20) {
                Spacer()
                StoryIdeaInput(storyGenerator: storyGenerator)
                
                StoryTimeSelector(storyGenerator: storyGenerator)
                
                StoryLanguageSelector(storyGenerator: storyGenerator)
                
                // Loading State
                if viewModel.isLoading {
                    VStack {
                        ProgressView()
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
                        textColor: .white
                    ) {
                        if storyGenerator.storyDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            showConfirmRandomStoryAlert = true
                        } else {
                            Task {
                                await viewModel.generateStory(
                                    prompt: storyGenerator.prompt,
                                    storyLanguage: storyGenerator.language.displayName
                                )
                            }
                            viewModel.dismissKeyboard()
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    Button(action: {
                        showKidInfoPopup = true
                    }) {
                        Text("Update your kids info")
                            .font(.ArialRoundedBold(size: 16))
                            .foregroundColor(.mainDarkBlue)
                            .underline()
                            .padding()
                    }
                    .frame(maxWidth: .infinity)
                    
                    Image("boy-reading")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 250, height: 250)
                        .rotationEffect(.degrees(-15))
                        .offset(y: -20)
                    }
            }
            .padding(.horizontal, 20)
            .blur(radius: showConfirmRandomStoryAlert ? 3 : 0)
            .disabled(showConfirmRandomStoryAlert)
            
            // Overlay Alert
            if showConfirmRandomStoryAlert {
                Color.black.opacity(0.4).ignoresSafeArea() // dim background
                
                ConfirmRandomStoryAlert(
                    onCancel: {
                        showConfirmRandomStoryAlert = false
                    },
                    onContinue: {
                        showConfirmRandomStoryAlert = false
                        Task {
                            await viewModel.generateStory(
                                prompt: storyGenerator.prompt,
                                storyLanguage: storyGenerator.language.displayName
                            )
                        }
                        viewModel.dismissKeyboard()
                    }
                )
                .transition(.scale.combined(with: .opacity))
                .zIndex(10)
            }
        }
        .animation(.easeInOut, value: showConfirmRandomStoryAlert)
        .navigationTitle("Generate Story")
        .navigationBarTitleDisplayMode(.inline)
        .alert(isPresented: $showErrorAlert) {
            Alert(title: Text("Error"), message: Text(errorMessage), dismissButton: .default(Text("OK")))
        }
        .onAppear {
            if !hasLaunchedBefore {
                hasLaunchedBefore = true
                showKidInfoPopup = true
            }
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
        .sheet(isPresented: $showKidInfoPopup) {
            KidInfoPopupView(storyGenerator: storyGenerator, isPresented: $showKidInfoPopup)
                .presentationDetents([.fraction(0.3)])
                .presentationDragIndicator(.visible)
        }
        
    }
}
