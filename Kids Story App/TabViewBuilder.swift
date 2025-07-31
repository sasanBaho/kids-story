//
//  SwiftUIView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-04.
//

import SwiftUI

struct TabViewBuilder: View {
    @EnvironmentObject var subMgr: SubscriptionManager
    
    @State private var selectedTab = 0
    @State private var selectedPrompt = ""
    @State private var selectedCategory: CategoryName = .adventure
    @StateObject private var myStoriesViewModel = MyStoriesViewModel()
    @StateObject private var ideaViewModel = StoryIdeaViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch selectedTab {
                case 0:
                    GenerateStoryView(initialPrompt: selectedPrompt, selectedTab: $selectedTab, categoryName: selectedCategory)
                        .environmentObject(subMgr)
                case 1:
                    MyStoriesView(viewModel: myStoriesViewModel, selectedTab: $selectedTab)
                        .environmentObject(subMgr)
                case 2:
                    StoryIdeaView(viewModel: ideaViewModel, selectedPrompt: $selectedPrompt, selectedCategory: $selectedCategory, selectedTab: $selectedTab)
                        .environmentObject(subMgr)
                case 3:
                    SettingView()
                        .environmentObject(subMgr)
                default:
                    GenerateStoryView(initialPrompt: selectedPrompt, selectedTab: $selectedTab, categoryName: selectedCategory)
                        .environmentObject(subMgr)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Custom TabBar
            HStack {
                TabButton(image: "book.pages.fill", title: NSLocalizedString("create_2", comment: ""), index: 0, selectedTab: $selectedTab)
                Spacer()
                TabButton(image: "books.vertical.fill", title: NSLocalizedString("mystorie_2", comment: ""), index: 1, selectedTab: $selectedTab)
                Spacer()
                TabButton(image: "list.bullet.rectangle.portrait.fill", title: NSLocalizedString("storyide_2", comment: ""), index: 2, selectedTab: $selectedTab)
                Spacer()
                TabButton(image: "gearshape.fill", title: NSLocalizedString("settings_2", comment: ""), index: 3, selectedTab: $selectedTab)
            }
            .frame(maxWidth: .infinity, maxHeight: 35)
            .padding(.top, 10)
            .padding(.horizontal)
            .background(Color.mainWhite)
            .overlay(
                Divider().frame(height: 0.5).background(.mainDarkGrey),
                alignment: .top
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        
    }
}

struct TabButton: View {
    var image: String
    var title: String
    var index: Int
    @Binding var selectedTab: Int
    
    var body: some View {
        VStack {
            Image(systemName: image)
                .font(.system(size: 24))
                .foregroundStyle(selectedTab == index ? .mainBlue : .mainLightGrey.opacity(0.5))
            
            Text(title)
                .font(.ArialRoundedBold(size: 10))
                .foregroundStyle(selectedTab == index ? .mainBlue : .mainLightGrey.opacity(0.5))
        }
        .padding(.horizontal, 10)
        .padding(.top, 5)
        .onTapGesture {
            selectedTab = index
        }
    }
}
