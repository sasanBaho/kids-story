//
//  NavigationBarModifier.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-12.
//

import SwiftUI

import SwiftUI

import SwiftUI

struct NavigationBarModifier: ViewModifier {
    var backgroundColor: Color
    var titleColor: Color = .white

    init(backgroundColor: Color, titleColor: Color = .white) {
        self.backgroundColor = backgroundColor
        self.titleColor = titleColor

        let uiBackground = UIColor(backgroundColor)
        let uiTitleColor = UIColor(titleColor)

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = uiBackground
        appearance.titleTextAttributes = [.foregroundColor: uiTitleColor, .font: UIFont.systemFont(ofSize: 20)]
        appearance.largeTitleTextAttributes = [.foregroundColor: uiTitleColor]

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }

    func body(content: Content) -> some View {
        content
    }
}
