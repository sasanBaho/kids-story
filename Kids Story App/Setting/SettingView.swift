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
                    if !subMgr.isSubscribed {
                        // MARK: - Subscription
                        Section(header:
                                    Text("Account")
                            .foregroundStyle(.mainBlue)
                        ) {
                            Button ("Subscribe for unlimited audio"){
                                showPaywall = true
                            }
                            .foregroundStyle(.primary)
                        }
                    }
                    
                    // MARK: - App Info
                    Section(header:
                                Text("Information")
                        .foregroundStyle(.mainBlue)
                    ) {
                        NavigationLink("Privacy policy") {
                            PrivacyPolicyView()
                        }
                        
                        NavigationLink("Terms of Use") {
                            TermsOfUse()
                        }
                        
                        NavigationLink("FAQ") {
                            FAQView()
                        }
                       
                    }
                    
                    // MARK: - App Info
                    /**
                     Section(header:
                                 Text("Connect With Us")
                         .foregroundStyle(.mainBlue)
                     ) {
                        
                         NavigationLink("Review app") {
                             // link to app store
                         }
                         
                         NavigationLink("Send feedback") {
                             //ContactFormView()
                         }

                         Link("Community Website", destination: URL(string: "kidsStory.app/community")!)
                             .foregroundStyle(.mainBlack)
                     }
                     
                     **/
                    
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Bundle.main.isDevBuild ? Button(action: {
                showAdminPanel = true
            }, label: {
                Image(systemName: "gearshape.fill")
                    .foregroundStyle(.mainDarkGrey)
            }) : nil
            )
        }
        .modifier(NavigationBarModifier(backgroundColor: .mainWhite, titleColor: .mainYellow))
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
