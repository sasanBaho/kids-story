//
//  TermsOfUse.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-16.
//

import SwiftUI

struct TermsOfUse: View {
    var versionedURL: URL {
            let base = "https://sasanbaho.github.io/kids-story-web/terms.html"
            let versioned = "\(base)?v=\(UUID().uuidString)"
            return URL(string: versioned)!
        }
    
    var body: some View {
        WebView(url: versionedURL)
            .navigationTitle(NSLocalizedString("terms_use", comment: ""))
            .navigationBarTitleDisplayMode(.inline)
            .edgesIgnoringSafeArea(.bottom)
    }
}
