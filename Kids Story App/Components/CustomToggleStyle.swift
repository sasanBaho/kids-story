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
                    .font(.custom("Arial Rounded MT Bold", size: 14))
                    .foregroundColor(.black.opacity(0.8))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                RoundedRectangle(cornerRadius: 12)
                    .fill(isOn ? .mainDarkBlue : .gray.opacity(0.6))
                    .frame(width: 40, height: 25)
                    .overlay(
                        Circle()
                            .fill(Color.mainGreen)
                            .padding(3)
                            .offset(x: isOn ? 7 : -7)
                            .animation(.easeInOut(duration: 0.2), value: isOn)
                    )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    ReadStoryView(storyTitle: "Title of Story", storyText: "Once upon a time ...", storyId: "")
}
