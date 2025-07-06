//
//  ConfirmRandomStoryAlert.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-06-02.
//

import SwiftUI

struct ConfirmRandomStoryAlert: View {    
    var onCancel: () -> Void
    var onGetIdeas: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Spacer()
                CloseButton(action: {
                    onCancel()
                })
                .padding(.trailing, 5)
            }
            
            Text("You haven’t entered a story idea!\nNeed inspiration? Explore our story ideas!")
                .font(.ArialRounded(size: 16))
                .lineSpacing(5)
                .multilineTextAlignment(.center)
                .font(.body)
                .padding(.horizontal)

            HStack(spacing: 0) {
                RoundedButton(title: "Cancel", backgroundColor: .mainBlue.opacity(0.5), textColor: .black.opacity(0.7), titleSize: 14) {
                    onCancel()
                }
                
                RoundedButton(title: "Get Ideas", backgroundColor: .mainLightGreen.opacity(0.5), textColor: .black.opacity(0.7), titleSize: 14) {
                    onGetIdeas()
                }
            }
        }
        .padding()
        .frame(maxWidth: 300)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.white)
                .shadow(radius: 5)
        )
    }
}
