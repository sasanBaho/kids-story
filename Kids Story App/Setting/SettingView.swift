//
//  SettingView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-06-11.
//

import SwiftUI

import SwiftUI

struct SettingView: View {
    @State private var isStopMusicAtEnd = true
    @State private var selectedMusic = "Calm Waves"
    let musicOptions = ["Calm Waves", "Lullaby", "Night Forest", "No Music"]

    var body: some View {
        NavigationStack {
            VStack {
                Form {
                    // MARK: - Subscription
                    Section(header: Text("Account")) {
                        NavigationLink("Subscribe") {
                            // Navigate to SubscribeView()
                        }
                    }
                    
                    // MARK: - App Info
                    Section(header: Text("Information")) {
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
                    }
                    
                    // MARK: - Story Playback
                    Section(header: Text("Story Playback")) {
                        Picker("Background Music", selection: $selectedMusic) {
                            ForEach(musicOptions, id: \.self) { music in
                                Text(music)
                            }
                        }
                        
                        Toggle("Stop Music When Story Ends", isOn: $isStopMusicAtEnd)
                    }
                }
            }
            .navigationTitle("Setting")
        }
    }
}


#Preview {
    SettingView()
}
