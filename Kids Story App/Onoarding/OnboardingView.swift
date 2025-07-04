//
//  BlobView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-03.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    
    @State private var currentPage = 0
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            id: 0,
            imageName: "boy-reading-book1",
            title: "Your child’s name in every adventure!",
            subtitle: "Your child’s name in every adventure!"
        ),
        OnboardingPage(
            id: 1,
            imageName: "boy-reading-book",
            title: "Personalize Your Stories",
            subtitle: "Enter their name, age and favorite themes to make each tale unique."
        ),
        OnboardingPage(
            id: 2,
            imageName: "girl-reading-book",
            title: "Discover Features",
            subtitle: "20+ languages, fun narration voices, and background music to spark imagination."
        )
    ]
    
    init() {
        UIPageControl.appearance().currentPageIndicatorTintColor = .orange
        UIPageControl.appearance().pageIndicatorTintColor       = .gray
    }

    var body: some View {
        VStack {

            // Page tab view
            TabView(selection: $currentPage) {
                ForEach(pages) { page in
                    OnboardingPageView(page: page)
                        .tag(page.id)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
            .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
            
            // Skip button
            HStack {
                if currentPage < pages.count - 1 {
                    Button("Skip") {
                        hasSeenOnboarding = true
                    }
                    .padding(.trailing)
                    .foregroundStyle(.mainDarkGrey)
                }
                
                Spacer()
                
                // Next / Get Started button
                Button(action: nextAction) {
                    Group {
                            if currentPage < pages.count - 1 {
                                Image(systemName: "arrow.right")
                                    .font(.title2)
                            } else {
                                Text("Get Started")
                                    .font(.headline)
                            }
                        }
                        .foregroundColor(.mainDarkGrey)
                }

            }
            .padding(50)
            
        }
    }

    
    private func nextAction() {
        if currentPage < pages.count - 1 {
            withAnimation {
                currentPage += 1
            }
        } else {
            hasSeenOnboarding = true
        }
    }
}

#Preview {
    OnboardingView()
}
