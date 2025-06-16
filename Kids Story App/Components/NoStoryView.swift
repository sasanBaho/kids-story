//
//  NoStoryView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-06-11.
//

import SwiftUI

struct NoStoryView: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        Text("You don't have any saved story.")
            .font(.title2)
            .foregroundColor(.gray)
            .padding()
        
        Button(action: {
            withAnimation {
                selectedTab = 2
            }
        }) {
            Text("Create your own story")
                .foregroundColor(.blue)
                .underline()
                .padding()
        }
        
        Button(action: {
            withAnimation {
                selectedTab = 0
            }
        }) {
            Text("Get some story ideas")
                .foregroundColor(.blue)
                .underline()
                .padding()
        }
    }
}
