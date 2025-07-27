//
//  StoryCardView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-17.
//

import SwiftUI
import FirebaseCore

struct StoryCardView: View {
    let story: StoryModel
    var cardColor: Color = .mainBlue
    
    var body: some View {
        
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        VStack (alignment: .leading, spacing: 5) {
                            Text(story.title)
                                .font(.ArialRoundedBold(size: 16))
                                .foregroundStyle(.mainBlue)
                            
                            Text("\(story.description)")
                                .font(.ArialRoundedBold(size: 15))
                                .multilineTextAlignment(.leading)
                                .foregroundStyle(.mainDarkGrey)
                                .lineLimit(2)
                                .lineSpacing(4)
                        }
                        .padding(.leading)
                        
                        Spacer()
                        
                        Image(systemName: "play.square")
                            .font(.system(size: 20))
                            .padding(.trailing, 10)
                            .foregroundStyle(Color.mainYellow)
                    }
                    .padding(.vertical, 10)
                    
                }
                
                HStack {
                    
                    HStack(spacing: 5) {
                        Image("language-icon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20) // Adjust size as needed
                            .opacity(0.6)
                        
                        Text(story.language)
                            .font(.ArialRoundedBold(size: 14))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(.mainBlue.opacity(0.1))
                    .cornerRadius(15)
                    .padding(.leading, 15)
                    
                    Spacer()
                    
                    Text(story.created_date.dateValue(), style: .date)
                        .font(.ArialRounded(size: 12))
                        .padding(.trailing, 10)
                        .foregroundStyle(.mainLightGrey)
                }
                .foregroundStyle(.mainBlack.opacity(0.7))
                .font(.ArialRounded(size: 14))
                .padding(.top, 5)
                
            }

        }        
    }
}
