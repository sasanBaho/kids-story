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
    
    let cardColors: [Color] = [.blue, .green, .purple, .orange, .pink, .teal, .indigo, .gray, .orange]
    let randomCardWidths: [CGFloat] = [1.1, 1.5, 1.2, 1.08, 1.4, 1.1, 1.2, 1.5]

    var body: some View {
        NavigationView {
            ZStack {
                FlyingLettersBackground()
                
                ScrollView {
                    VStack(alignment: .leading) {
                        ForEach(Array(viewModel.storyIdeaCategories.enumerated()), id: \.1.id) { index, category in
                            StoryIdeaCard(
                                category: category,
                                cardWidth: randomCardWidths[index],
                                cardColor: cardColors[index],
                                isExpanded: expandedCategory == category.id,
                                onToggleExpand: {
                                    if expandedCategory == category.id {
                                        expandedCategory = nil
                                    } else {
                                        expandedCategory = category.id
                                    }
                                }
                            )
                            .padding(.bottom, index == viewModel.storyIdeaCategories.count - 1 ? 0 : 10)
                        }
                    }
                    .padding()
                }
                .navigationTitle("Story ideas")
            }
        }
        .onAppear {
            viewModel.fetchStoryCategories()
        }
    }
}

#Preview {
    StoryIdeaView()
}
