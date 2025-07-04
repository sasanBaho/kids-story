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

extension Double {
    var formattedTime: String {
        let minutes = Int(self) / 60
        let seconds = Int(self) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

extension Bundle {
    var isDevBuild: Bool {
        if let raw = object(forInfoDictionaryKey: "ShowAdminPanel") as? String {
            return raw.caseInsensitiveCompare("YES") == .orderedSame
        }
        return false
    }
}
