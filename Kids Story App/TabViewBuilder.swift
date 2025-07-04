//
//  SwiftUIView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-04.
//

import SwiftUI

struct TabViewBuilder: View {
    
    @State private var selectedTab = 0
    @State private var selectedPrompt = ""
    @State private var selectedCategory: CategoryName = .adventure
    @StateObject private var myStoriesViewModel = MyStoriesViewModel()
    @Binding var isSubscribed: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch selectedTab {
                case 0:
                    GenerateStoryView(initialPrompt: selectedPrompt, selectedTab: $selectedTab, categoryName: selectedCategory, isSubscribed: $isSubscribed)

                case 1:
                    MyStoriesView(viewModel: myStoriesViewModel, selectedTab: $selectedTab, isSubscribed: $isSubscribed)
                case 2:
                    StoryIdeaView(selectedTab: $selectedTab, selectedPrompt: $selectedPrompt, selectedCategory: $selectedCategory)
                case 3:
                    SettingView(isSubscribed: $isSubscribed)
                default:
                    GenerateStoryView(initialPrompt: selectedPrompt, selectedTab: $selectedTab, categoryName: selectedCategory, isSubscribed: $isSubscribed)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Custom TabBar
            HStack {
                TabButton(image: "book.pages.fill", title: "Create Story", index: 0, selectedTab: $selectedTab)
                Spacer()
                TabButton(image: "books.vertical.fill", title: "My Stories", index: 1, selectedTab: $selectedTab)
                Spacer()
                TabButton(image: "list.bullet.rectangle.portrait.fill", title: "Story idea", index: 2, selectedTab: $selectedTab)
                Spacer()
                TabButton(image: "gearshape.fill", title: "Setting", index: 3, selectedTab: $selectedTab)
            }
            .frame(maxWidth: .infinity, maxHeight: 35)
            .padding(.top, 10)
            .padding(.horizontal)
            .background(Color.white)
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

#Preview {
    TabViewBuilder(isSubscribed: .constant(false))
}
