//
//  ConfirmRandomStoryAlert.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-06-02.
//

import SwiftUI

struct EmptyStoryAlert: View {    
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
            
            Text(NSLocalizedString("haven_t_entered", comment: ""))
                .font(.ArialRounded(size: 16))
                .lineSpacing(5)
                .multilineTextAlignment(.center)
                .font(.body)
                .padding(.horizontal)

            HStack(spacing: 0) {
                RoundedButton(title: NSLocalizedString("cancel", comment: ""), backgroundColor: .mainBlue, textColor: .mainWhite, titleSize: 14) {
                    onCancel()
                }
                
                RoundedButton(title: NSLocalizedString("getideas", comment: ""), backgroundColor: .mainYellow.opacity(0.5), textColor: .mainBlack.opacity(0.8), titleSize: 14) {
                    onGetIdeas()
                }
            }
        }
        .padding()
        .frame(maxWidth: 300)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.mainWhite)
                .shadow(radius: 5)
        )
    }
}
