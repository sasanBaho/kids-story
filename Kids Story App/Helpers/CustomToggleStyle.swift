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
            HStack(alignment: .center) {  // Ensuring text and toggle are aligned properly
                Text("Use my kid's name as a main character")
                    .font(.custom("Arial Rounded MT Bold", size: 16))
                    .foregroundColor(.mainLightYellow)
                    .multilineTextAlignment(.leading)  // Ensure multi-line text aligns left
                    .frame(maxWidth: .infinity, alignment: .leading)  // Force leading alignment

                RoundedRectangle(cornerRadius: 12)
                    .fill(isOn ? Color.mainDarkGreen : Color.gray)
                    .frame(width: 40, height: 25)
                    .overlay(
                        Circle()
                            .fill(Color.mainLightYellow)
                            .padding(3)
                            .offset(x: isOn ? 7 : -7)
                            .animation(.easeInOut(duration: 0.2), value: isOn)
                    )
            }
            .frame(maxWidth: .infinity, alignment: .leading) // Ensure HStack aligns to the left
        }
    }
}
