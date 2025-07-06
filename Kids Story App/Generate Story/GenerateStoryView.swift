//
//  GenerateStoryView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-09.
//
import SwiftUI

struct GenerateStoryView: View {
    var initialPrompt: String
    var categoryName: CategoryName
    
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var showStoryView = false
    @State private var showKidInfoPopup = false
    @State private var showConfirmRandomStoryAlert = false
    @State private var navigateToStoryIdea = false
    
    @Binding var selectedTab: Int
    @Binding var isSubscribed: Bool
    
    @StateObject var viewModel = GenerateStoryViewModel()
    @StateObject private var storyGenerator = StoryGenerator()
    
    @AppStorage("hasLaunchedBefore") private var hasLaunchedBefore = false
    
    init(initialPrompt: String, selectedTab: Binding<Int>, categoryName: CategoryName, isSubscribed: Binding<Bool>) {
        self.initialPrompt = initialPrompt
        self.categoryName = categoryName
        self._selectedTab = selectedTab
        self._isSubscribed = isSubscribed
        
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
                            backgroundColor: .mainBlue,
                            textColor: .white
                        ) {
                            if storyGenerator.storyDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                showConfirmRandomStoryAlert = true
                            } else {
                                Task {
                                    await viewModel.generateStory(
                                        prompt: storyGenerator.getPrompt(with: categoryName),
                                        storyLanguage: storyGenerator.language.displayName
                                    )
                                }
                                viewModel.dismissKeyboard()
                            }
                        }
                        
                        RoundedButton(
                            title: "Get story ideas!",
                            backgroundColor: .clear,
                            borderColor: .mainDarkGrey,
                            borderWidth: 2,
                            textColor: .mainDarkGrey
                        ) {
                            selectedTab = 2
                        }
                        
                        if storyGenerator.kidsName.isEmpty {
                            Button(action: {
                                showKidInfoPopup = true
                            }) {
                                Text("Enter your kids info")
                                    .font(.ArialRoundedBold(size: 16))
                                    .foregroundStyle(.mainGreen)
                                    .underline()
                                    .padding()
                            }
                            .frame(maxWidth: .infinity)
                        }

                        Spacer()
                                                
                    }
                    .padding(.horizontal, 40)
                    .padding(.top, 30)
                    .blur(radius: showConfirmRandomStoryAlert ? 3 : 0)
                    .disabled(showConfirmRandomStoryAlert)
                    
                }
                .frame(maxWidth: .infinity)
                .ignoresSafeArea(edges: .bottom)
                // overlay your logo at the very top, independent of the VStack
                .overlay(alignment: .bottom) {
                    Blobs(imageName: "girl-reading-book", imageSize: 170)
                        .frame(width: 320, height: 320)
                        .padding(.bottom, 0)
                        .ignoresSafeArea(edges: .all)
                        .offset(x: 0, y: 100)
                }
                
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
                    viewModel: viewModel,
                    storyDescription: storyGenerator.storyDescription,
                    storyLanguage: storyGenerator.language.displayName,
                    isBookmarked: false,
                    storyId: "",
                    isSubscribed: $isSubscribed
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
