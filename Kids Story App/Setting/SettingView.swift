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
    @EnvironmentObject var subMgr: SubscriptionManager
    
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    
    @State var showPaywall = false
    @State var showAdminPanel = false

    var body: some View {
        NavigationStack {
            VStack {
                Form {
                    //if !subMgr.isSubscribed {
                        // MARK: - Subscription
                        Section(header:
                                    Text("Account")
                            .foregroundStyle(.mainBlue)
                        ) {
                            Button ("Upgrade for unlimited audio"){
                                showPaywall = true
                            }
                        }
                    //}
                    
                    // MARK: - App Info
                    Section(header:
                                Text("Information")
                        .foregroundStyle(.mainBlue)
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
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Bundle.main.isDevBuild ? Button(action: {
                showAdminPanel = true
            }, label: {
                Image(systemName: "gearshape.fill")
                    .foregroundStyle(.mainDarkGrey)
            }) : nil
            )
        }
        .modifier(NavigationBarModifier(backgroundColor: .white, titleColor: .mainGreen))
        .sheet(isPresented: $showPaywall) {
            PaywallView(
                displayCloseButton: true
            )
        }
        .sheet(isPresented: $showAdminPanel) {
            AdminView()
        }
    }

}
