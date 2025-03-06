//
//  RoundedButton.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-05.
//

import SwiftUI

struct RoundedButton: View {
    var title: String
    var backgroundColor: Color
    var shadowColor: Color
    var textColor: Color
    var action: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            Button(action: action) {
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(shadowColor)
                        .frame(maxWidth: .infinity, maxHeight: 40)
                        .offset(x: -1, y: 6)

                    RoundedRectangle(cornerRadius: 10)
                        .fill(backgroundColor)
                        .frame(maxWidth: .infinity, maxHeight: 40)
                        .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 3)

                    Text(title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(textColor)
                        .frame(maxWidth: .infinity, minHeight: 40)
                }
            }
        }
    }
}


#Preview {
    RoundedButton(title: "Next", backgroundColor: .blue, shadowColor: .green, textColor: .white, action: {})
}
