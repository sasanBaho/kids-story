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
            title: NSLocalizedString("create_personalized_where", comment: ""),
            subtitle: NSLocalizedString("turn_everyday_moments", comment: "")
        ),
        OnboardingPage(
            id: 1,
            imageName: "languages",
            title: NSLocalizedString("20_languages", comment: ""),
            subtitle: NSLocalizedString("great_exploring_languages", comment: "")
        ),
        OnboardingPage(
            id: 2,
            imageName: "idea-categories",
            title: NSLocalizedString("endless", comment: ""),
            subtitle: NSLocalizedString("browse_themed_categories", comment: "")
        ),
        OnboardingPage(
            id: 3,
            imageName: "bookmark",
            title: NSLocalizedString("save_favorite", comment: ""),
            subtitle: NSLocalizedString("tap_bookmark_keep", comment: "")
        )
    ]
    
    init() {
        UIPageControl.appearance().currentPageIndicatorTintColor = .mainYellow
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
                    Button(NSLocalizedString("skip", comment: "")) {
                        hasSeenOnboarding = true
                    }
                    .padding(.trailing)
                    .foregroundStyle(.mainYellow)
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
                                Text(NSLocalizedString("started", comment: ""))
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
