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
    
    var body: some View {
        ZStack (alignment: .bottom) {
            VStack {
                ZStack{
                    RoundedRectangle(cornerRadius: 10)
                        .fill(.mainDarkBlue)
                        .frame(maxWidth: .infinity, maxHeight: 50, alignment: .bottom)
                        
                    
                    HStack (alignment: .bottom){
                        Text(story.language)
                            .font(.ArialRoundedBold(size: 14))
                            .foregroundColor(.mainLightGreen)
                        
                        Spacer()
                        
                        Text(story.created_date.dateValue(), style: .date)
                            .font(.ArialRounded(size: 12))
                            .foregroundColor(.mainLightBlue)
                    }
                    .offset(y: 10)
                    .padding(.horizontal)
                }
            }
            .frame(alignment: .bottom)
            .offset(y: 26)
            
            VStack(alignment: .leading, spacing: 8) {
                
                HStack {

                    VStack (alignment: .leading) {
            
                        Text("\(story.description)")
                                .font(.ArialRoundedBold(size: 15))
                                .foregroundColor(.mainGreen)
                        
                        Text(story.title)
                            .font(.ArialRoundedBold(size: 18))
                            .foregroundColor(.mainDarkBlue)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "play.square.fill")
                        .font(.system(size: 40))
                        .opacity(0.2)
                        
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.mainLightBlue)
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 10
                )
            )
        }
        .padding()
    }
}


#Preview {
    StoryCardView(story: StoryModel(storyId: "12321", userId: "54654", created_date: Timestamp(date: Date()), likes: 2, description: "A boy who love to play football", language: "English", title: "Kevin, The best Player", text: "Once upon a time in a small town, there were a boy name Kevin who loved to play football"))
}
