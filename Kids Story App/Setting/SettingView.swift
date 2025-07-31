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
                                    Text(NSLocalizedString("account", comment: ""))
                            .foregroundStyle(.mainBlue)
                        ) {
                            Button (NSLocalizedString("subscribe_unlimited_audio", comment: "")){
                                showPaywall = true
                            }
                            .foregroundStyle(.primary)
                        }
                    }
                    
                    // MARK: - App Info
                    Section(header:
                                Text(NSLocalizedString("information", comment: ""))
                        .foregroundStyle(.mainBlue)
                    ) {
                        NavigationLink(NSLocalizedString("privacy_policy", comment: "")) {
                            PrivacyPolicyView()
                        }
                        
                        NavigationLink(NSLocalizedString("terms_use", comment: "")) {
                            TermsOfUse()
                        }
                        
                        NavigationLink(NSLocalizedString("faq", comment: "")) {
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
            .navigationTitle(NSLocalizedString("settings", comment: ""))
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
