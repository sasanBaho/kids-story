//
//  ConfirmRandomStoryAlert.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-06-02.
//

import SwiftUI

struct ConfirmRandomStoryAlert: View {
    var onCancel: () -> Void
    var onContinue: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Text("Generate a Random Story?")
                .font(.title3.bold())
                .multilineTextAlignment(.center)

            Text("You haven’t entered a story idea. Would you like to continue with a random topic?")
                .multilineTextAlignment(.center)
                .font(.body)
                .padding(.horizontal)

            HStack(spacing: 16) {
                Button(action: onCancel) {
                    Text("Cancel")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(10)
                }

                Button(action: onContinue) {
                    Text("Continue")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.mainDarkBlue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
            .padding(.horizontal)
        }
        .padding()
        .frame(maxWidth: 300)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(radius: 10)
        )
    }
}
