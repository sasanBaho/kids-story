//
//  StoryIdeaCard.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-23.
//

import SwiftUI

struct StoryIdeaCard: View {
    let category: StoryCategory
    var isExpanded: Bool
    var icon: String = ""
    var onToggleExpand: () -> Void
    var onTap: (CategoryName, String) -> Void

    @State private var showAllItems = false
    private let maxItems = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            // Title ABOVE the card
            HStack (alignment: .center){
                Image(icon)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40)
                
                VStack (alignment: .leading, spacing: 3){
                    Text((category.name.displayName))
                        .font(.ArialRoundedBold(size: 16))
                        .foregroundStyle(.mainBlue)
                    
                    HStack(spacing: 5) {
                        Text("\(category.ideas.count) " + NSLocalizedString("ideas", comment: ""))
                        
                        /// TODO: Add hasNew boolian to firebase for each category
                        /**
                        Image(systemName: "circle.fill")
                            .font(.system(size: 5))
                            .foregroundStyle(hasNew ? .mainOrange : .clear)
                        **/
                    }
                    .font(.ArialRoundedBold(size: 12))
                    .foregroundStyle(.mainDarkGrey)

                }
                .padding(.leading, 10)

                Spacer()
                
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .foregroundStyle(.mainBlue)
                    .font(.system(size: 18))
                    .padding(.trailing, 25)
            }
            .padding(.leading)
            .onTapGesture {
                withAnimation(.easeInOut) {
                    onToggleExpand()
                }
            }

            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(itemsToShow, id: \.self) { idea in
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Text(idea)
                                    .font(.ArialRoundedBold(size: 15))
                                    .foregroundStyle(.mainDarkGrey)
                                    .multilineTextAlignment(.leading)
                                    .lineLimit(2)
                                    .padding(.vertical, 10)
                                    .padding(.horizontal)
                                    .lineSpacing(6)
                                
                                Spacer()
                                
                                Image(systemName: "play.square")
                                    .font(.system(size: 20))
                                    .padding(.trailing, 10)
                                    .foregroundStyle(.mainYellow)
                            }
                            
                            if idea != itemsToShow.last {
                                Divider()
                            }
                            
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            switch category.name {
                            case .biography:
                                onTap(category.name, (idea + " " + NSLocalizedString("biography", comment: "")))
                            case .country:
                                onTap(category.name, (NSLocalizedString("all_about", comment: "")  + " " + idea))
                            default:
                                onTap(category.name, idea)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 15)
            .animation(.easeInOut, value: showAllItems)
        }
    }

    private var itemsToShow: [String] {
        isExpanded ? category.ideas : Array(category.ideas.prefix(maxItems))
    }
}
