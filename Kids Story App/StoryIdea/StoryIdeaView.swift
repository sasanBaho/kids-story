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
                    Text(viewModel.errorMessage ?? "Sorry, something went wrong. Please try again later.")
                        .padding()
                        .font(.ArialRounded(size: 17))
                        .foregroundColor(.mainLightGrey)
                        .lineLimit(nil)
                } else {
                    ScrollView  {
                        HStack {
                            TextField("Search ideas ...", text: $viewModel.searchText)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .padding(.leading)
                            
                            Button {
                                viewModel.searchText = ""
                            } label: {
                                Image(systemName: viewModel.searchText.isEmpty ? "magnifyingglass" : "xmark.circle")
                                    .foregroundColor(.mainGreen)
                                    .padding(.trailing)
                            }

                        }
                        .padding(.top, 10)
                        
                        if viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            // Default category list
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
                                                .frame(height: 0.5)
                                                .background(Color.mainLightGreen)
                                        }
                                    }
                                }
                        } else {
                            // Search results
                            if viewModel.results.isEmpty {
                                Text("No matching ideas found.")
                                    .foregroundColor(.gray)
                                    .padding()
                                
                                Spacer()
                                
                                Blobs()
                                    .frame(width: 300, height: 300)
                            } else {
                                    VStack(spacing: 12) {
                                        ForEach(viewModel.results, id: \.self) { idea in
                                            if let category = categories.first(where: { $0.ideas.contains(idea) }) {
                                                StoryIdeaCard(
                                                    category: StoryCategory(id: category.id, name: category.name, ideas: [idea]),
                                                    isExpanded: true,
                                                    icon: category.name.rawValue,
                                                    onToggleExpand: {},
                                                    onTap: { catName, prompt in
                                                        selectedPrompt   = prompt
                                                        selectedCategory = catName
                                                        selectedTab      = 0
                                                    }
                                                )
                                            }
                                        }
                                    }
                                    .padding(.top)
                                
                            }
                        }
                    }
                }
            }
            .modifier(NavigationBarModifier(backgroundColor: .white, titleColor: .mainGreen))
            .navigationTitle("Story Ideas")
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
