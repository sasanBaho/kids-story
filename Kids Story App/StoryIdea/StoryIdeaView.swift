//
//  StoryIdeaView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-04-09.
//

import SwiftUI

import SwiftUI

struct StoryIdeaView: View {
    @StateObject private var viewModel = StoryIdeaViewModel()
    @State private var expandedCategory: String? = nil
    @State private var navigateToGenerateStory: Bool = false
    @State private var selectedPrompt: String = ""
    
    var body: some View {
        NavigationStack {
                ScrollView {
                    VStack(alignment: .leading) {
                        ForEach(Array(viewModel.storyIdeaCategories.enumerated()), id: \.1.id) { index, category in
                            StoryIdeaCard(
                                category: category,
                                cardWidth: viewModel.randomCardWidths[index],
                                cardColor: viewModel.cardColors[index],
                                isExpanded: expandedCategory == category.id,
                                icon: viewModel.icon[index],
                                onToggleExpand: {
                                    if expandedCategory == category.id {
                                        expandedCategory = nil
                                    } else {
                                        expandedCategory = category.id
                                    }
                                },
                                onTap: { categoryName, storyPrompt in
                                    selectedPrompt = storyPrompt
                                    navigateToGenerateStory = true
                                }
                            )
                            .padding(.bottom, index == viewModel.storyIdeaCategories.count - 1 ? 0 : 10)
                            
                            Divider()
                        }
                    }
                    .padding()
                }
                .navigationTitle("Story ideas")
                .navigationDestination(isPresented: $navigateToGenerateStory) {
                    GenerateStoryView(initialPrompt: selectedPrompt)
                }
        }
        .onAppear {
            viewModel.fetchStoryCategories()
        }
    }
}
