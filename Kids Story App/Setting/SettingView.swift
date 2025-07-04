//
//  SettingView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-06-11.
//

import SwiftUI
import RevenueCat
import RevenueCatUI

import SwiftUI

struct SettingView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    
    @Binding var isSubscribed: Bool
    
    @State var showPaywall = false
    @State var showAdminPanel = false

    var body: some View {
        NavigationStack {
            VStack {
                Form {
                    if !isSubscribed {
                        // MARK: - Subscription
                        Section(header:
                                    Text("Account")
                            .foregroundStyle(.mainPurple)
                        ) {
                            Button ("Upgrade for unlimited audio"){
                                showPaywall = true
                            }
                        }
                    }
                    
                    // MARK: - App Info
                    Section(header:
                                Text("Information")
                        .foregroundStyle(.mainPurple)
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
            .navigationBarItems(trailing: Bundle.main.isDevBuild ? Button(action: {
                showAdminPanel = true
            }, label: {
                Image(systemName: "gearshape.fill")
                    .foregroundColor(.mainDarkGrey)
            }) : nil
            )
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(
                displayCloseButton: true
            )
        }
        .sheet(isPresented: $showAdminPanel) {
            AdminView(isSubscribed: $isSubscribed)
        }
    }

}
