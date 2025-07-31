//
//  MyStoriesView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-14.
//

import SwiftUI

struct MyStoriesView: View {
    @EnvironmentObject var subMgr: SubscriptionManager
    @EnvironmentObject var audioCredits: AudioCreditsModel
    
    @ObservedObject var viewModel: MyStoriesViewModel
    @Binding var selectedTab: Int
    
    @State private var showStoryView = false
    @State private var selectedStory: StoryModel? = nil
    
    var selectedVoice: OpenAITTS.VoiceType = .alloy
    
    var body: some View {
        NavigationStack {
            VStack {
                if viewModel.isLoading {
                    ProgressView(NSLocalizedString("loading", comment: ""))
                        .font(.title2)
                        .padding()
                } else if viewModel.filteredStories.isEmpty {
                    
                    NoStoryView(selectedTab: $selectedTab)
                    
                } else {
                    List {
                        ForEach(Array(viewModel.filteredStories.enumerated()), id: \.element.storyId) { index, story in
                            StoryCardView(story: story)
                                .onTapGesture {
                                    selectedStory = story
                                    showStoryView = true
                                }
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) {
                                        viewModel.deleteStory(story)
                                    } label: {
                                        Label(NSLocalizedString("delete", comment: ""), systemImage: "trash")
                                    }
                                }
                                .listRowSeparator(.hidden)

                            // Show divider only if not the last item
                            if index < viewModel.filteredStories.count - 1 {
                                Divider()
                                    .padding(.vertical, 0)
                                    .listRowInsets(EdgeInsets())
                            }
                        }
                    }
                    .listStyle(.plain)
                    .environment(\.defaultMinListRowHeight, 0)
                }
                Spacer()
            }
            .refreshable {
                await viewModel.fetchUserStories()
            }
            .navigationTitle(NSLocalizedString("my_storie", comment: ""))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: languagePicker)
            .task {
                if !viewModel.isSignedIn {
                    try? await viewModel.signInAnonymous()
                }
                
                if !viewModel.hasFetchedStories {
                    viewModel.isLoading = true
                    await viewModel.fetchUserStories()
                }
            }
            
        }
        .modifier(NavigationBarModifier(backgroundColor: .mainWhite, titleColor: .mainYellow))
        .onChange(of: viewModel.selectedLanguage) { _ in
            viewModel.filterStoriesByLanguage()
        }
        // Show the sheet when a story is selected
        .fullScreenCover(item: $selectedStory) { story in
            ReadStoryView(
                viewModel: {
                    let vm = GenerateStoryViewModel()
                    vm.storyTitle     = story.title
                    vm.storyText      = story.text
                    vm.storyLanguage  = story.language
                    vm.selectedVoice  = selectedVoice
                    vm.isLoading      = false
                    vm.audioURL       = story.audioURL
                    return vm
                }(),
                storyDescription: story.description,
                storyLanguage: story.language,
                isBookmarked: true,
                storyId: story.storyId,
                audioCredits: audioCredits,
                subscriptionManager: subMgr
            )
            .presentationDetents([.fraction(1.0)])
            .presentationDragIndicator(.visible)
        }
    }
    
    private var languagePicker: some View {
        Menu {
            // The menu content: a list of languages
            ForEach(viewModel.getAvailableLanguages(), id: \.self) { language in
                Button {
                    viewModel.selectedLanguage = language
                } label: {
                    Text(language)
                }
            }
        } label: {
            // The label shown in the navigation bar (globe icon)
            HStack {
                Image("language-icon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 28) // Adjust size as needed
                    .opacity(0.6)
                
                Image(systemName: "chevron.down")
                    .foregroundStyle(Color.mainBlack)
                    .frame(width: 20, height: 20)
                    .opacity(0.6)
            }
        }
    }

}
