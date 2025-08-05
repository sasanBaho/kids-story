//
//  NavigationBarModifier.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-12.
//

import SwiftUI

struct NavigationBarModifier: ViewModifier {
    var backgroundColor: Color = .mainWhite
    var titleColor: Color = .mainOrange
    var fontName: String
    var fontSize: CGFloat

    init(backgroundColor: Color = .mainWhite, titleColor: Color = .mainOrange, fontName: String = "ArialRoundedMTBold", fontSize: CGFloat = 20) {
        self.backgroundColor = backgroundColor
        self.titleColor = titleColor
        self.fontName = fontName
        self.fontSize = fontSize

        let uiBackground = UIColor(backgroundColor)
        let uiTitleColor = UIColor(titleColor)
        let appFont = UIFont(name: fontName, size: fontSize) ?? UIFont.systemFont(ofSize: fontSize)

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = uiBackground
        appearance.titleTextAttributes = [.foregroundColor: uiTitleColor, .font: appFont]
        appearance.largeTitleTextAttributes = [.foregroundColor: uiTitleColor, .font: appFont]

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }

    func body(content: Content) -> some View {
        content
    }
}
