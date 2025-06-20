//
//  SettingView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-06-11.
//

import SwiftUI

import SwiftUI

struct SettingView: View {

    var body: some View {
        NavigationStack {
            VStack {
                Form {
                    // MARK: - Subscription
                    Section(header:
                                Text("Account")
                        .foregroundStyle(.mainDarkBlue)
                    ) {
                        NavigationLink("Subscribe") {
                            // Navigate to SubscribeView()
                        }
                    }
                    
                    // MARK: - App Info
                    Section(header:
                                Text("Information")
                        .foregroundStyle(.mainDarkBlue)
                    ) {
                        NavigationLink("Terms and Conditions") {
                            // Navigate to TermsView()
                        }
                        NavigationLink("Contact Us") {
                            // Navigate to ContactView()
                        }
                        NavigationLink("Rules") {
                            // Navigate to RulesView()
                        }
                        Link("Community Website", destination: URL(string: "https://yourcommunitysite.com")!)
                            .foregroundStyle(.black)
                    }
                    
                }
            }
            .navigationTitle("Setting")
        }
    }
}
