//
//  NoStoryView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-06-11.
//

import SwiftUI

struct NoStoryView: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        VStack(alignment: .center) {
            Blobs(imageName: "boy-reading-book1")
                .frame(width: 250, height: 250)
                .padding()
            
            Text("You don't have any saved story.")
                .font(.ArialRoundedBold(size: 18))
                .foregroundStyle(.gray)
                .padding()
            
            RoundedButton(title: "Create your custom story", backgroundColor: .mainBlue, textColor: .mainWhite) {
                selectedTab = 0
            }
            
            RoundedButton(title: "Get story ideas", backgroundColor: .mainYellow.opacity(0.5), textColor: .mainBlack.opacity(0.7)) {
                selectedTab = 2
            }
          
        }
        .padding()

    }
}
