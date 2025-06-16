//
//  StoryIdeaView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-04-09.
//

import SwiftUI

struct StoryIdeaView: View {
    @StateObject private var viewModel = StoryIdeaViewModel()
    @State private var expandedCategory: String? = nil
    @State private var navigateToGenerateStory: Bool = false
    
    @Binding private var selectedPrompt: String
    @Binding var selectedTab: Int
    
    init(selectedTab: Binding<Int>, selectedPrompt: Binding<String>) {
        self._selectedTab = selectedTab
        self._selectedPrompt = selectedPrompt
    }
    
    var body: some View {
        NavigationStack {
            VStack (spacing: 0) {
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
                                    selectedTab = 0
                                }
                            )
                            .padding(.bottom, index == viewModel.storyIdeaCategories.count - 1 ? 0 : 10)
                            
                            Divider()
                        }
                    }
                    .ignoresSafeArea()
                    .padding()
                }
            }
            .navigationTitle("Story ideas")
            .navigationBarBackButtonHidden()
            .navigationDestination(isPresented: $navigateToGenerateStory) {
                GenerateStoryView(initialPrompt: selectedPrompt, selectedTab: $selectedTab)
            }
        }
        .task {
            viewModel.fetchStoryCategories()
        }
    }
}
 
#Preview {
    StoryIdeaView(selectedTab: .constant(1), selectedPrompt: .constant("Victor hugo"))
}
