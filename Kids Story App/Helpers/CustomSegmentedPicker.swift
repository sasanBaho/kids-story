//
//  CustomSegmentedPicker.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-05.
//

import SwiftUI

struct CustomSegmentedPicker<SelectionValue: Hashable, Content: View>: View {
    @Binding var selection: SelectionValue
    let items: [SelectionValue]
    let content: (SelectionValue) -> Content
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(items, id: \.self) { item in
                Button(action: {
                    selection = item
                }) {
                    content(item)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .foregroundColor(.mainLightYellow)
                .background(
                    (selection == item ? Color.mainDarkGreen : Color.clear)
                        .cornerRadius(8)
                        .animation(.easeInOut(duration: 0.2), value: selection) // Apply animation here
                )
                
            }
        }
        .background(RoundedRectangle(cornerRadius: 8).stroke(Color.mainLightYellow, lineWidth: 1)) // Overall background
        .cornerRadius(8)
    }
}
