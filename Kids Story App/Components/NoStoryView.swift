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
            
            Text(NSLocalizedString("don_t_saved", comment: ""))
                .font(.ArialRoundedBold(size: 18))
                .foregroundStyle(.gray)
                .padding()
            
            RoundedButton(title: NSLocalizedString("create_custom", comment: ""), backgroundColor: .mainBlue, textColor: .mainWhite) {
                selectedTab = 0
            }
            
            RoundedButton(title: NSLocalizedString("get_story_idea", comment: ""), backgroundColor: .mainYellow.opacity(0.5), textColor: .mainBlack.opacity(0.7)) {
                selectedTab = 2
            }
          
        }
        .padding()

    }
}
