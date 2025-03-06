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
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                Button(action: {
                    selection = item
                }) {
                    content(item)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .foregroundColor(.mainOrange)
                .background(
                    (selection == item ? Color.mainDarkGreen : Color.clear)
                        .cornerRadius(8)
                        .animation(.easeInOut(duration: 0.2), value: selection)
                )
                
                if index != items.count - 1 {
                    Rectangle()
                        .fill(Color.mainDarkGreen)
                        .frame(width: 1, height: 20)
                }
            }
        }
        .background(RoundedRectangle(cornerRadius: 8).stroke(Color.mainDarkGreen, lineWidth: 2))
        .cornerRadius(8)
    }
}
