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
                        ForEach(viewModel.filteredStories, id: \.storyId) { story in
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
        HStack {
            Picker("", selection: $viewModel.selectedLanguage) {
                ForEach(viewModel.getAvailableLanguages(), id: \.self) { language in
                    Text(language).tag(language)
                }
            }
            .pickerStyle(MenuPickerStyle())
            .frame(width: 120)
        }
        
    }
}
