//
//  GenerateStoryView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-09.
//
import SwiftUI
import RevenueCatUI

struct GenerateStoryView: View {
    var initialPrompt: String
    var categoryName: CategoryName
    
    @EnvironmentObject var subMgr: SubscriptionManager
    @EnvironmentObject var audioCredits: AudioCreditsModel
    
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var showStoryView = false
    @State private var showKidInfoPopup = false
    @State private var showConfirmRandomStoryAlert = false
    @State private var navigateToStoryIdea = false
    @State var showPaywall = false
    
    @Binding var selectedTab: Int
    
    @StateObject var viewModel = GenerateStoryViewModel()
    @StateObject private var storyGenerator = StoryGenerator()
    
    @AppStorage("hasLaunchedBefore") private var hasLaunchedBefore = false
    
    init(initialPrompt: String, selectedTab: Binding<Int>, categoryName: CategoryName) {
        self.initialPrompt = initialPrompt
        self.categoryName = categoryName
        self._selectedTab = selectedTab
        
        let generator = StoryGenerator()
        generator.storyDescription = initialPrompt
        _storyGenerator = StateObject(wrappedValue: generator)
    }
    
    var body: some View {
        let validation = storyGenerator.storyDescriptionValidation
        
        NavigationStack {
            ZStack {
                // 1. Background tap area
                Color.clear
                // Makes the whole area tappable
                    .contentShape(Rectangle())
                    .onTapGesture {
                        viewModel.dismissKeyboard()
                    }
                
                VStack(alignment: .leading, spacing: 20) {
                    ScrollView {
                        
                        Spacer()
                                                
                        StoryIdeaInput(storyGenerator: storyGenerator, selectedTab: $selectedTab)
                        
                        StoryTimeSelector(storyGenerator: storyGenerator)
                        
                        StoryLanguageSelector(storyGenerator: storyGenerator)
                        
                        if !storyGenerator.kidsName.isEmpty {
                            KidName(storyGenerator: storyGenerator)
                                .onTapGesture {
                                    showKidInfoPopup = true
                                }
                        }
                        
                        RoundedButton(
                            title: NSLocalizedString("create_my_story", comment: ""),
                            backgroundColor: !validation.isValid ? .gray : Color.mainBlue,
                            textColor: .mainWhite
                        ) {
                            if storyGenerator.storyDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                showConfirmRandomStoryAlert = true
                            } else {
                                Task {
                                    viewModel.storyTitle = ""

                                    await viewModel.generateStory(
                                        prompt: storyGenerator.getPrompt(with: categoryName),
                                        storyLanguage: storyGenerator.language.displayName
                                    )
                                }
                                viewModel.dismissKeyboard()
                            }
                        }
                        .disabled(!validation.isValid)
                                                
                        if storyGenerator.kidsName.isEmpty {
                            Button(action: {
                                showKidInfoPopup = true
                            }) {
                                Text(NSLocalizedString("enter_kids_info", comment: ""))
                                    .font(.ArialRoundedBold(size: 16))
                                    .foregroundStyle(.mainOrange)
                                    .underline()
                                    .padding()
                            }
                            .frame(maxWidth: .infinity)
                        }

                        Blobs(imageSize: 170)
                            .frame(width: 320, height: 320)
                            .padding(.bottom, 0)
                            .ignoresSafeArea(.keyboard, edges: .all)
                        
                        Spacer()
                                                
                    }
                    .padding(.horizontal, 40)
                    .padding(.top, 30)
                    .blur(radius: showConfirmRandomStoryAlert ? 3 : 0)
                    .disabled(showConfirmRandomStoryAlert)
                    .scrollIndicators(.hidden)
                    
                }
                .padding(.top, 40)
                .frame(maxWidth: .infinity)
                
                // Overlay Alert
                if showConfirmRandomStoryAlert {
                    Color.mainBlack.opacity(0.4).ignoresSafeArea() // dim background
                    
                    EmptyStoryAlert(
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
            .background(Color.mainLightGrey.opacity(0.1))
            .ignoresSafeArea(edges: .top)
            .animation(.easeInOut, value: showConfirmRandomStoryAlert)
            .navigationBarBackButtonHidden()
            .navigationBarTitleDisplayMode(.automatic)
            .alert(isPresented: $showErrorAlert) {
                Alert(title: Text(NSLocalizedString("error", comment: "")), message: Text(errorMessage), dismissButton: .default(Text(NSLocalizedString("ok", comment: ""))))
            }
            .task {
                _ = try? await viewModel.userSubscriptionLogToFirebase(isSubscribed: subMgr.isSubscribed)
            }
            .onAppear {
                if !hasLaunchedBefore {
                    hasLaunchedBefore = true
                    showKidInfoPopup = true
                }
            }
            .onReceive(subMgr.$subscriptionStatusIsReady) { ready in
                if ready && !subMgr.isSubscribed && !subMgr.didShowPaywallThisSession {
                    showPaywall = true
                    subMgr.didShowPaywallThisSession = true
                }
            }
            .fullScreenCover(isPresented: $viewModel.showReadingView) {
                ReadStoryView(
                    viewModel: viewModel,
                    storyDescription: storyGenerator.storyDescription,
                    storyLanguage: storyGenerator.language.displayName,
                    isBookmarked: false,
                    storyId: "",
                    audioCredits: audioCredits,
                    subscriptionManager: subMgr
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
            .fullScreenCover(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }
}
