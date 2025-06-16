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
    @State private var navigateToStoryIdea = false
    
    @Binding var selectedTab: Int
    
    @StateObject var viewModel = GenerateStoryViewModel()
    @StateObject private var storyGenerator = StoryGenerator()
    
    @AppStorage("hasLaunchedBefore") private var hasLaunchedBefore = false
    
    init(initialPrompt: String, selectedTab: Binding<Int>) {
        self.initialPrompt = initialPrompt
        self._selectedTab = selectedTab
        
        let generator = StoryGenerator()
        generator.storyDescription = initialPrompt
        _storyGenerator = StateObject(wrappedValue: generator)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 1. Background tap area
                Color.clear
                // Makes the whole area tappable
                    .contentShape(Rectangle())
                    .onTapGesture {
                        viewModel.dismissKeyboard()
                    }
                VStack(spacing: 0) {
                    
                    VStack(alignment: .leading, spacing: 20) {
                        
                        StoryIdeaInput(storyGenerator: storyGenerator)
                        
                        StoryTimeSelector(storyGenerator: storyGenerator)
                        
                        StoryLanguageSelector(storyGenerator: storyGenerator)
                        
                        if !storyGenerator.kidsName.isEmpty {
                            KidName(storyGenerator: storyGenerator)
                                .onTapGesture {
                                    showKidInfoPopup = true
                                }
                        }
                        
                        RoundedButton(
                            title: "Create my story!",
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
                        
                        RoundedButton(
                            title: "Get story ideas!",
                            backgroundColor: .clear,
                            borderColor: .mainYellow,
                            borderWidth: 2,
                            textColor: .mainYellow
                        ) {
                            selectedTab = 2
                        }
                        
                        if storyGenerator.kidsName.isEmpty {
                            Button(action: {
                                showKidInfoPopup = true
                            }) {
                                Text("Enter your kids info")
                                    .font(.ArialRoundedBold(size: 16))
                                    .foregroundColor(.mainDarkBlue)
                                    .underline()
                                    .padding()
                            }
                            .frame(maxWidth: .infinity)
                        }

                        Spacer()
                    }
                    .padding(.horizontal, 40)
                    .blur(radius: showConfirmRandomStoryAlert ? 3 : 0)
                    .disabled(showConfirmRandomStoryAlert)
                }
                .frame(maxWidth: .infinity)
                
                // Overlay Alert
                if showConfirmRandomStoryAlert {
                    Color.black.opacity(0.4).ignoresSafeArea() // dim background
                    
                    ConfirmRandomStoryAlert(
                        onCancel: {
                            showConfirmRandomStoryAlert = false
                        },
                        onGetIdeas: {
                            selectedTab = 2
                        }
                    )
                    .transition(.scale.combined(with: .opacity))
                    .zIndex(10)
                }
            }
            .animation(.easeInOut, value: showConfirmRandomStoryAlert)
            .navigationTitle("Create story! ")
            .navigationBarBackButtonHidden()
            .navigationBarTitleDisplayMode(.automatic)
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
                ReadStoryView(
                    storyId: "",
                    storyText: viewModel.storyText,
                    storyTitle: viewModel.storyTitle,
                    storyLanguage: storyGenerator.language.displayName,
                    storyDescription: storyGenerator.storyDescription,
                    isBookmark: false,
                    voice: viewModel.selectedVoice,
                    isLoading: $viewModel.isLoading
                )
                .presentationDetents([.fraction(1.0)])
                .presentationDragIndicator(.visible)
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
}
#Preview {
    GenerateStoryView(initialPrompt: "", selectedTab: .constant(0))
}
