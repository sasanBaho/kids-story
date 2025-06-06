//
//  MyStoriesView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-14.
//

import SwiftUI

struct MyStoriesView: View {
    @ObservedObject var viewModel: MyStoriesViewModel
    @Binding var selectedTab: Int
    @State private var showStoryView = false
    @State private var selectedStory: StoryModel? = nil
    
    var selectedVoice: OpenAITTS.VoiceType = .alloy
    
    var body: some View {
        NavigationStack {
            VStack {
                if viewModel.isLoading {
                    ProgressView("Loading stories...")
                        .font(.title2)
                        .padding()
                } else if viewModel.filteredStories.isEmpty {
                    Text("You don't have any saved story.")
                        .font(.title2)
                        .foregroundColor(.gray)
                        .padding()
                    
                    Button(action: {
                        withAnimation {
                            selectedTab = 2
                        }
                    }) {
                        Text("Create your own story")
                            .foregroundColor(.blue)
                            .underline()
                            .padding()
                    }
                    
                    Button(action: {
                        withAnimation {
                            selectedTab = 0
                        }
                    }) {
                        Text("Get some story ideas")
                            .foregroundColor(.blue)
                            .underline()
                            .padding()
                    }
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
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                                .listRowSeparator(.hidden)

                            // Show divider only if not the last item
                            if index < viewModel.filteredStories.count - 1 {
                                Divider()
                                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
                            }
                        }
                    }
                    .listStyle(.plain)

                }
            }
            .refreshable {
                await viewModel.fetchUserStories()
            }
            .navigationTitle("My Stories")
            .navigationBarTitleDisplayMode(.automatic)
            .navigationBarItems(trailing: languagePicker)
            .onAppear {
                Task {
                    if !viewModel.isSignedIn {
                        try? await viewModel.signInAnonymous()
                    }
                    
                    if !viewModel.hasFetchedStories {
                        viewModel.isLoading = true
                        await viewModel.fetchUserStories()
                    }
                }
            }
            
        }
        .onChange(of: viewModel.selectedLanguage) { _ in
            viewModel.filterStoriesByLanguage()
        }
        // Show the sheet when a story is selected
        .sheet(item: $selectedStory) { story in
            ReadStoryView(storyId: story.id, storyText: story.text, storyTitle: story.title, storyLanguage: story.language, storyDescription: story.description, isBookmark: true, voice: selectedVoice)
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
                    .foregroundStyle(Color.black)
                    .frame(width: 20, height: 20)
                    .opacity(0.6)
            }
        }
    }

}
