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
    var cardColor: Color = .mainPurple
    
    var body: some View {
        
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        VStack (alignment: .leading, spacing: 5) {
                            Text(story.title)
                                .font(.ArialRoundedBold(size: 16))
                                .foregroundColor(.mainPurple)
                            
                            Text("\(story.description)")
                                .font(.ArialRoundedBold(size: 15))
                                .multilineTextAlignment(.leading)
                                .foregroundColor(.gray)
                                .lineLimit(2)
                        }
                        .padding(.leading)
                        
                        Spacer()
                        
                        Image(systemName: "play.square")
                            .font(.system(size: 40))
                            .padding(.trailing, 10)
                            .foregroundStyle(Color.mainLightGreen)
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
                }
                .foregroundColor(.black.opacity(0.7))
                .font(.ArialRounded(size: 14))
                .padding(.top, 5)
                
            }

        }        
    }
}
