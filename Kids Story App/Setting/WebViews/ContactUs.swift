//
//  ContactUs.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-08-04.
//

import SwiftUI

struct ContactUsView: View {
    let url = URL(string: "https://kidsstory.app/contact/")!
    
    var body: some View {
        WebView(url: url)
            .navigationTitle(NSLocalizedString("contact_with_us", comment: ""))
            .navigationBarTitleDisplayMode(.inline)
            .edgesIgnoringSafeArea(.bottom)
    }
}

