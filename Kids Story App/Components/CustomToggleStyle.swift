//
//  CustomToggleStyle.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-05.
//

import SwiftUI

struct CustomToggleStyle: ToggleStyle {
    @Binding var isOn: Bool
    var text: Text
    
    func makeBody(configuration: Configuration) -> some View {
        Button(action: {
            isOn.toggle()
        }) {
            HStack(alignment: .center) {
                text
                    .font(.ArialRoundedBold(size: 14))
                    .foregroundStyle(.mainDarkGrey)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(2)
                
                RoundedRectangle(cornerRadius: 12)
                    .fill(isOn ? .mainYellow : .mainLightGrey)
                    .frame(width: 40, height: 25)
                    .overlay(
                        Circle()
                            .fill(Color.mainWhite)
                            .padding(3)
                            .offset(x: isOn ? 7 : -7)
                            .animation(.easeInOut(duration: 0.2), value: isOn)
                    )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

