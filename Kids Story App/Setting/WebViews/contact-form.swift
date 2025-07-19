//
//  contact-form.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-18.
//

import SwiftUI

struct ContactFormView: View {
    var versionedURL: URL {
        let base = "https://kidsstory.app/contact-form/"
        let versioned = "\(base)?v=\(UUID().uuidString)"
        return URL(string: versioned)!
    }
    
    var body: some View {
        WebView(url: versionedURL)
            .navigationTitle("Contact us")
            .navigationBarTitleDisplayMode(.inline)
            .edgesIgnoringSafeArea(.bottom)
    }
}
