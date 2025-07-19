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
            title: "Create a personalized stories where your child is hero",
            subtitle: "Turn everyday moments—like Kevin didn't like to share his toys with his friends but one day ... —into a magical, personalized adventure."
        ),
        OnboardingPage(
            id: 1,
            imageName: "languages",
            title: "Stories in 20+ Languages",
            subtitle: "Perfect for bilingual families or kids discovering a new language through fun, narrated tales."
        ),
        OnboardingPage(
            id: 2,
            imageName: "idea-categories",
            title: "Endless Story Ideas",
            subtitle: "Browse themed categories \nSave your child’s favorite story to listen to at bedtime!"
        ),
        OnboardingPage(
            id: 3,
            imageName: "bookmark",
            title: "Save Your Favorite Stories",
            subtitle: "Tap the bookmark to keep your best stories in one place and listen to stories you love—anytime, anywhere."
        )
    ]
    
    init() {
        UIPageControl.appearance().currentPageIndicatorTintColor = .mainLightGreen
        UIPageControl.appearance().pageIndicatorTintColor       = .gray
    }

    var body: some View {
        VStack {

            // Page tab view
            TabView(selection: $currentPage) {
                ForEach(pages) { page in
                    OnboardingPageView(page: page)
                        .tag(page.id)
                        .padding(.bottom, 40)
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
                    .foregroundStyle(.mainLightGreen)
                    .font(.ArialRoundedBold(size: 14))
                    .underline()
                }
                
                Spacer()
                
                // Next / Get Started button
                Button(action: nextAction) {
                    Group {
                            if currentPage < pages.count - 1 {
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.title2)
                            } else {
                                Text("Get Started")
                                    .font(.ArialRoundedBold(size: 14))
                                    .underline()
                            }
                        }
                        .foregroundStyle(.mainBlue)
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
