//
//  PrivacyPolicyView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-16.
//

import SwiftUI

struct PrivacyPolicyView: View {
    let versionedURL = URL(string: "https://sasanbaho.github.io/kids-story-web/?v=\(UUID().uuidString)")!
    
    var body: some View {
        WebView(url: versionedURL)
            .navigationTitle(NSLocalizedString("privacy_policy", comment: ""))
            .navigationBarTitleDisplayMode(.inline)
            .edgesIgnoringSafeArea(.bottom)
    }
}
