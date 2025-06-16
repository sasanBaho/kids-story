//
//  CloseButton.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-06-06.
//

import SwiftUI

struct CloseButton: View {
    var action: () -> Void
    var icon: String = "xmark.circle.fill"
    var size: CGFloat = 24
    var color: Color = .mainDarkBlue

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size))
                .foregroundColor(color)
        }
        .buttonStyle(PlainButtonStyle()) // To avoid default button styling
    }
}
