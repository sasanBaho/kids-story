//
//  StoryIdeaCard.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-23.
//

import SwiftUI

struct StoryIdeaCard: View {
    let category: StoryCategory
    var cardWidth: CGFloat
    var cardColor: Color
    var isExpanded: Bool
    var onToggleExpand: () -> Void

    @State private var showAllItems = false
    private let maxItems = 2

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            // Title ABOVE the card
            Text(category.id.capitalized.replacingOccurrences(of: "_", with: " & ") + ":")
                .font(.ArialRoundedBold(size: 18))
                .padding(.leading, 15)

            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    ForEach(itemsToShow, id: \.self) { idea in
                        VStack(alignment: .leading, spacing: 0) {
                            Text(idea)
                                .font(.ArialRounded(size: 16))
                                .multilineTextAlignment(.leading)
                                .lineLimit(2)
                                .padding(.vertical, 10)
                                .padding(.horizontal)

                            Divider()
                        }
                    }
                    if category.ideas.count > maxItems {
                        HStack {
                            Spacer()

                            Button {
                                withAnimation(.easeInOut) {
                                    onToggleExpand()
                                }
                            } label: {
                                HStack(spacing: 5) {
                                    Spacer()
                                    
                                    Text(isExpanded ? "Show Less" : "See More")
                                        
                                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                }
                                .foregroundColor(cardColor)
                                .font(.ArialRounded(size: 14))
                                .padding(.vertical, 10)
                            }
                            Spacer()
                        }
                        .background(cardColor.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(cardColor, lineWidth: 2)
                )
            }
            .frame(width: UIScreen.main.bounds.width / cardWidth)
            .animation(.easeInOut, value: showAllItems)
        }
        .padding(.bottom, 10)
    }

    private var itemsToShow: [String] {
        isExpanded ? category.ideas : Array(category.ideas.prefix(maxItems))
    }
}
