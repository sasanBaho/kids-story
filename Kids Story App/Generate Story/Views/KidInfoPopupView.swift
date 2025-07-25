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
                CloseButton(
                    action: {
                    isPresented = false
                    },
                    icon: storyGenerator.kidsName.isEmpty ? "xmark.circle.fill" : "checkmark.circle.fill",
                    color: storyGenerator.kidsName.isEmpty ? .mainBlue : .green
                )
                .padding(.top, 20)
            }

            // Content
            KidNameSection(storyGenerator: storyGenerator)
            AgeSelectionSection(storyGenerator: storyGenerator)

            Spacer()
        }
        .padding()
        .background(Color.mainWhite)
        .cornerRadius(20)
    }
}
