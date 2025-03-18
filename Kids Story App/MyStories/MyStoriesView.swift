//
//  MyStoriesView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-14.
//

import SwiftUI

struct MyStoriesView: View {
    @StateObject private var viewModel = MyStoriesViewModel()
    @State private var showStoryView = false  // State variable for the sheet
    @State private var selectedStory: StoryModel? = nil  // Store selected story to pass to ReadStoryView
    
    var body: some View {
        NavigationView {
            VStack {
                if viewModel.filteredStories.isEmpty {
                    Text("No stories available")
                        .font(.title2)
                        .foregroundColor(.gray)
                        .padding()
                } else {
                    List(viewModel.filteredStories, id: \.storyId) { story in
                        StoryCardView(story: story)
                            .onTapGesture {
                                selectedStory = story
                                showStoryView = true
                            }
                    }
                }
            }
            .navigationTitle("My Stories")
            .navigationBarItems(trailing: languagePicker)
            .onAppear {
                Task {
                    try await viewModel.signInAnonymous()
                    await viewModel.fetchUserStories()
                }
            }
            .onChange(of: viewModel.selectedLanguage) { _ in
                viewModel.filterStoriesByLanguage()
            }
            // Show the sheet when a story is selected
            .sheet(item: $selectedStory) { story in
                ReadStoryView(storyTitle: story.title, storyText: story.text, storyId: story.storyId)
                    .presentationDetents([.fraction(1.0)])
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private var languagePicker: some View {
        Picker("", selection: $viewModel.selectedLanguage) {
            ForEach(viewModel.getAvailableLanguages(), id: \.self) { language in
                Text(language).tag(language)
            }
        }
        .pickerStyle(MenuPickerStyle())
        .frame(width: 120) // Adjust width for better UI
    }
}

#Preview {
    MyStoriesView()
}
