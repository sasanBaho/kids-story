//
//  StoryIdeaCard.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-23.
//

import SwiftUI

struct StoryIdeaCard: View {
    var body: some View {
        VStack {
            VStack (alignment: .leading, spacing: 5) {
                Text("Custom Story")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("A boy who shares his toys with his friends.")
                Text("A kid who didn't like brush his teeth and at the end he understood how important it is.")
                Text("A kid who didn't like brush his teeth and at the end he understood how important it is.")
            }
            .frame(height: 60)
            .padding()
           
            
            HStack {
                Spacer()
                Image(systemName: "chevron.down")
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(.white.opacity(0.5))
        }
        .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.black, lineWidth: 1)
            )
        .background(.mainGreen.opacity(0.3))
        .padding()
    }
}

#Preview {
    StoryIdeaCard()
}
