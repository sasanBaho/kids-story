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
    private let maxItems = 2

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            // Title ABOVE the card
            HStack (alignment: .bottom){
                Image(icon)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40)
                
                Text((category.name.displayName) + ":")
                    .font(.ArialRoundedBold(size: 18))
                    .foregroundStyle(.mainBlue)
                
                Spacer()
            }
            .padding([.leading, .top], 15)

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
                                onTap(category.name, (idea + " Biography"))
                            case .country:
                                onTap(category.name, ("All about " + idea))
                            default:
                                onTap(category.name, idea)
                            }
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
                                HStack() {
                                    //Spacer()
                                  //  HStack {
//                                        Text(isExpanded ? "Show Less" : "See More")
//                                            .font(.ArialRounded(size:12))
                                            
                                        Image(systemName: isExpanded ? "minus.circle.fill" : "plus.circle.fill")
                                   // }
                                    //.frame(minHeight: 30)
                                    //.padding(.horizontal, 10)
                                    .foregroundStyle(.mainBlue.opacity(0.5))
                                    .font(.system(size: 18))
                                    //.cornerRadius(15)
                                    
                                }
//                                .foregroundStyle(.mainDarkGrey)
//                                .padding(.vertical, 10)
                            }
                            Spacer()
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
