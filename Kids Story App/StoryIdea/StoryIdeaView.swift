//
//  StoryIdeaView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-04-09.
//

import SwiftUI

struct StoryIdeaView: View {
    @StateObject private var viewModel = StoryIdeaViewModel()
    @State private var expandedCategories: [String: Bool] = [:]
    @State private var navigateToGenerateStory: Bool = false
    
    @Binding private var selectedPrompt: String
    @Binding private var selectedCategory: CategoryName
    @Binding var selectedTab: Int
    
    init(selectedTab: Binding<Int>, selectedPrompt: Binding<String>, selectedCategory: Binding<CategoryName>) {
        self._selectedTab = selectedTab
        self._selectedPrompt = selectedPrompt
        self._selectedCategory = selectedCategory
    }
    
    var body: some View {
        let categories = viewModel.storyIdeaCategories
        
        NavigationStack {
            if categories.isEmpty {
                Text(viewModel.errorMessage ?? "Sorry, something went wrong. Please try again later.")
                    .padding()
                    .font(.ArialRounded(size: 17))
                    .foregroundColor(.mainLightGrey)
                    .lineLimit(nil)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(categories.indices, id: \.self) { idx in
                        let category = categories[idx]
                        let isOpen = expandedCategories[category.id] ?? false
                        let iconName = category.name.rawValue
                        
                        StoryIdeaCard(
                            category: category,
                            isExpanded: isOpen,
                            icon: iconName,
                            onToggleExpand: {
                                expandedCategories[category.id] = !(expandedCategories[category.id] ?? false)
                            },
                            onTap: { catName, prompt in
                                selectedPrompt   = prompt
                                selectedCategory = catName
                                selectedTab      = 0
                            }
                        )
                        .padding(.bottom, idx == categories.count - 1 ? 0 : 10)
                        
                        if idx < categories.count - 1 {
                            Divider()
                                .frame(height: 0.5)
                                .background(Color.mainLightGreen)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Story Ideas")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden()
        }
        .task {
            viewModel.fetchStoryCategories()
        }
    }
}
