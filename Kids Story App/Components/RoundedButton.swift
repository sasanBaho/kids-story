//
//  RoundedButton.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-05.
//

import SwiftUI

struct RoundedButton: View {
    var title: String
    var icon: String? = nil
    var backgroundColor: Color
    var borderColor: Color? = nil
    var borderWidth: CGFloat = 2
    var textColor: Color
    var titleSize: CGFloat? = nil
    var action: () -> Void
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Button(action: action) {
                ZStack(alignment: .topLeading) {
                    
                    RoundedRectangle(cornerRadius: 10)
                        .fill(backgroundColor)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(borderColor ?? .clear, lineWidth: borderWidth)
                        )
                        .frame(maxWidth: .infinity, maxHeight: 40)
                    
                    HStack (alignment: .center) {
                        
                        Text(title)
                            .font(.ArialRoundedBold(size: titleSize ?? 18))
                            .foregroundStyle(textColor)
                            .frame(minHeight: 40)
                            .padding(.horizontal)
                        
                        if let icon {
                            Image(systemName: icon)
                                .foregroundStyle(textColor)
                                .font(.system(size: 16))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    
                }
            }
            .padding(.horizontal)
            .padding(.top, 10)
        }
    }
}
