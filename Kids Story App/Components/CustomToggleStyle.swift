//
//  CustomToggleStyle.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-05.
//

import SwiftUI

struct CustomToggleStyle: ToggleStyle {
    @Binding var isOn: Bool

    func makeBody(configuration: Configuration) -> some View {
        Button(action: {
            isOn.toggle()
        }) {
            HStack(alignment: .center) {
                Text("Use my kid's name as a main character")
                    .font(.custom("Arial Rounded MT Bold", size: 16))
                    .foregroundColor(.mainOrange)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)

                RoundedRectangle(cornerRadius: 12)
                    .fill(isOn ? Color.mainDarkGreen : Color.gray)
                    .frame(width: 40, height: 25)
                    .overlay(
                        Circle()
                            .fill(Color.mainOrange)
                            .padding(3)
                            .offset(x: isOn ? 7 : -7)
                            .animation(.easeInOut(duration: 0.2), value: isOn)
                    )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
