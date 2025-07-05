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
    
    var body: some View {
        VStack {
            HStack {
                Spacer()
                
                Text("Admin Panel")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(.mainBlue)
                
                Spacer()
                
                CloseButton(action: {
                    dismiss()
                })
            }
            .padding()
            
            List {
                
                Button("Show Onboarding", action: {
                    hasSeenOnboarding = false
                })
                
            }
            .listStyle(.plain)
        }
    }
}
