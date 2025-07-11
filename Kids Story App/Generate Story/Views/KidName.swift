//
//  KidNameEditi.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-06-09.
//

import SwiftUI

struct KidName: View {
    @ObservedObject var storyGenerator: StoryGenerator
    
    var body: some View {
        HStack {
            Text("Kid's name:")
                .font(.ArialRoundedBold(size: 16))
                .foregroundStyle(.mainDarkGrey)
            
            Spacer()
            
            Text(storyGenerator.kidsName)
                .font(.ArialRoundedBold(size: 16))
                .foregroundStyle(.mainBlue)
                .underline()
        }
        .padding(.bottom)
    }
}
