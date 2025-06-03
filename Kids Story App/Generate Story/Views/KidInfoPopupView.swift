//
//  KidInfoPopupView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-06-02.
//

import SwiftUI

struct KidInfoPopupView: View {
    @ObservedObject var storyGenerator: StoryGenerator
    @Binding var isPresented: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Close Button at top right
            HStack {
                Spacer()
                Button(action: {
                    isPresented = false
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.mainPurple)
                }
            }

            // Content
            KidNameSection(storyGenerator: storyGenerator)
            AgeSelectionSection(storyGenerator: storyGenerator)

            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .shadow(radius: 10)
    }
}
