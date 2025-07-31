//
//  StoryIdeaView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-04-09.
//

import SwiftUI

struct StoryIdeaView: View {
    @ObservedObject var viewModel: StoryIdeaViewModel
    @State private var expandedCategories: [String: Bool] = [:]
    @State private var navigateToGenerateStory: Bool = false
    
    @Binding var selectedPrompt: String
    @Binding var selectedCategory: CategoryName
    @Binding var selectedTab: Int
    
    var body: some View {
        let categories = viewModel.storyIdeaCategories
        
        NavigationStack {
            VStack {
                if categories.isEmpty {
                    Text(viewModel.errorMessage ?? NSLocalizedString("loading_2", comment: ""))
                        .padding()
                        .font(.ArialRounded(size: 17))
                        .foregroundColor(.mainLightGrey)
                        .lineLimit(nil)
                } else {
                    ScrollView  {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(Array(categories.enumerated()), id: \.element.id) { index, category in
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
                                
                                if category.id != categories.last?.id {
                                    Divider()
                                        .background(Color.gray)
                                }
                            }
                        }
                        .padding(.top, 15)
                    }
                }
            }
            .modifier(NavigationBarModifier(backgroundColor: .mainWhite, titleColor: .mainYellow))
            .navigationTitle(NSLocalizedString("storyide", comment: ""))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden()
            .task {
                if !viewModel.hasFetchedCategories {
                    await viewModel.fetchStoryCategories()
                }
            }
        }
    }
    
}
