//
//  AdminView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-04.
//

import SwiftUI

struct AdminView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State var userId: String? = ""
    
    var body: some View {
        VStack {
            HStack {
                Spacer()
                
                Text("Admin Panel")
                    .font(.ArialRoundedBold(size: 20))
                    .foregroundStyle(.mainBlue)
                
                Spacer()
                
                CloseButton(action: {
                    dismiss()
                })
            }
            .padding()
            
            List {
                if let userId {
                    Text("userId: \( userId)")
                        .font(.ArialRoundedBold(size: 12))
                        .onTapGesture {
                            UIPasteboard.general.string = userId
                        }
                }
                
                
                Button("Show Onboarding", action: {
                    hasSeenOnboarding = false
                })
                
            }
            .listStyle(.plain)
            
        }
        .onAppear {
            Task {
                let user = try AuthenticationManager.shared.getAuthenticatedUser()
                userId = user.uid
            }
        }
    }
}
