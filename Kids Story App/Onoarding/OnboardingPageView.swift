//
//  OnboardingPageView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-04.
//

import SwiftUI

// MARK: - Data Model
struct OnboardingPage: Identifiable {
    let id: Int
    let imageName: String
    let title: String
    let subtitle: String
}

// MARK: - Single Page View
struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
         
            Text(page.title)
                .font(.ArialRoundedBold(size: 28))
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .padding(.top, 40)
                .foregroundStyle(.primary)
            
            // Shapes
            ZStack {
                Blobs()
                
                Image(page.imageName)
                    .resizable()
                    .frame(width: 240, height: 240)
            }
            .aspectRatio(1, contentMode: .fit)
            
            Text(page.subtitle)
                .font(.ArialRoundedBold(size: 15))
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            
            Spacer()
        }
    }
}

#Preview {
    OnboardingView()
}
