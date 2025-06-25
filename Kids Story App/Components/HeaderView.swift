//
//  HeaderView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-06-11.
//

import SwiftUI

struct HeaderView: View {
    var title: String
    
    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(.mainLightGreen)
                .frame(maxWidth: .infinity, maxHeight: 120)
                //.rotationEffect(Angle(degrees: -7))
                //.ignoresSafeArea()
                //.offset(x: -155, y: -10)
            
            ZStack() {
                Rectangle()
                    .fill(.mainPurple)
                    .frame(maxWidth: .infinity, maxHeight: 80)
                    .cornerRadius(4)
                   // .ignoresSafeArea()
                    //.rotationEffect(Angle(degrees: -4))
                    
                
                Text(title)
                    .font(.ArialRoundedBold(size: 22))
                    .foregroundColor(.white)
                    .fontWidth(.expanded)
                    .padding(.horizontal)
                    //.offset(y: -10)
            }
            //.offset(x: -95, y: -30)
            
        }
        .frame(maxWidth: .infinity)
        .ignoresSafeArea(edges: .top)
        .background(Color.clear)
    }
}

#Preview {
   StoryIdeaView(selectedTab: .constant(1), selectedPrompt: .constant("Victor hugo"))
}

