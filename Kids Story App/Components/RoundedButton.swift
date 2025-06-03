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
    var textColor: Color
    var action: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            Button(action: action) {
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(backgroundColor)
                        .frame(maxWidth: .infinity, maxHeight: 40)
                    HStack (alignment: .center) {
                        Text(title)
                            .font(.ArialRoundedBold(size: 18))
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
