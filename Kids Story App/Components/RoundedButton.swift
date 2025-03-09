//
//  RoundedButton.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-05.
//

import SwiftUI

struct RoundedButton: View {
    var title: String
    var icon: String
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
                    HStack (alignment: .center) {
                        
                        Text(title)
                            .font(.custom("Arial Rounded MT Bold", size: 18))
                            .foregroundColor(textColor)
                            .frame(minHeight: 40)
                        
                        Image(systemName: icon)
                            .foregroundColor(textColor)
                            .font(.system(size: 18))
                    }
                    .frame(maxWidth: .infinity)
                    
                }
            }
        }
    }
}


#Preview {
    RoundedButton(title: "Next", icon: "book.pages.fill", backgroundColor: .blue, shadowColor: .green, textColor: .white, action: {})
}
