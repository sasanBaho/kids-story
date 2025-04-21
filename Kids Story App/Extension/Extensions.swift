//
//  FontExtensions.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-20.
//

import SwiftUI

extension Font {
    static func ArialRoundedBold(size: CGFloat) -> Font {
        return .custom("Arial Rounded MT Bold", size: size)
    }
    
    static func ArialRounded(size: CGFloat) -> Font {
        return .custom("Arial Rounded MT", size: size)
    }
}

extension Notification.Name {
    static let newStoryAdded = Notification.Name("newStoryAdded")
}
