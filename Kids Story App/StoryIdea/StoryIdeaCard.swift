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
    var icon: String
    var onToggleExpand: () -> Void
    var onTap: (String, String) -> Void

    @State private var showAllItems = false
    private let maxItems = 2

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            // Title ABOVE the card
            HStack (alignment: .bottom){
                Image(icon)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40)
                
                Text(category.id.capitalized.replacingOccurrences(of: "_", with: " & ") + ":")
                    .font(.ArialRoundedBold(size: 18))
                
                Spacer()
            }
            .padding(.leading, 15)

            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(itemsToShow, id: \.self) { idea in
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Text(idea)
                                    .font(.ArialRounded(size: 16))
                                    .multilineTextAlignment(.leading)
                                    .lineLimit(2)
                                    .padding(.vertical, 10)
                                    .padding(.horizontal)
                                
                                Spacer()
                                
                                Image(systemName: "play.square")
                                    .font(.system(size: 20))
                                    .opacity(0.4)
                                    .padding(.trailing, 10)
                            }
                            
                            
                            if idea != itemsToShow.last {
                                Divider()
                            }
                            
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            onTap(category.id, idea)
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
                        .stroke(cardColor, lineWidth: 1)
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
