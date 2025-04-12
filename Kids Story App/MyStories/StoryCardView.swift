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
    var cardColor: Color = .indigo
    
    var body: some View {
        
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        VStack (alignment: .leading){
                            Text("\(story.description)")
                                .font(.ArialRoundedBold(size: 15))
                                .multilineTextAlignment(.leading)
                                .lineLimit(2)
                            
                            Text(story.title)
                                .font(.ArialRoundedBold(size: 18))
                                .foregroundColor(.gray)
                        }
                        .padding(.leading)

                        Spacer()
                        
                        Image(systemName: "play.square")
                            .font(.system(size: 20))
                            .opacity(0.4)
                            .padding(.trailing, 10)
                    }
                    .padding(.vertical, 10)
                    
                }
                
                HStack {
                    
                    HStack(spacing: 5) {
                        Text(story.language)
                            .font(.ArialRoundedBold(size: 14))
                            .padding(.leading)
                        Spacer()
                        
                        Text(story.created_date.dateValue(), style: .date)
                            .font(.ArialRounded(size: 12))
                            .padding(.trailing, 10)
                    }
                    .foregroundColor(cardColor)
                    .font(.ArialRounded(size: 14))
                    .padding(.vertical, 10)
                    
                    Spacer()
                }
                .background(cardColor.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                
            }
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(cardColor, lineWidth: 2)
            )
        }
        .padding(.horizontal)
        
    }
}
