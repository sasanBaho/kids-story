//
//  SwiftUIView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-04.
//

import SwiftUI

struct TabViewBuilder: View {
    
    @State private var selectedTab = 1
    @StateObject private var myStoriesViewModel = MyStoriesViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch selectedTab {
                case 0:
                    StoryIdeaView()
                case 1:
                    MyStoriesView(viewModel: myStoriesViewModel, selectedTab: $selectedTab)
                case 2:
                    GenerateStoryView(initialPrompt: "")
                case 3:
                    Text("Setting")
                default:
                    StoryIdeaView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Custom TabBar
            HStack {
                TabButton(image: "list.bullet.rectangle.portrait.fill", title: "Story idea", index: 0, selectedTab: $selectedTab)
                Spacer()
                TabButton(image: "books.vertical.fill", title: "My Stories", index: 1, selectedTab: $selectedTab)
                Spacer()
                TabButton(image: "book.pages.fill", title: "Create Story", index: 2, selectedTab: $selectedTab)
                Spacer()
                TabButton(image: "gearshape.fill", title: "Setting", index: 3, selectedTab: $selectedTab)
            }
            .frame(maxWidth: .infinity, maxHeight: 35)
            .padding(.top, 10)
            .padding(.horizontal)
            .background(Color.white)
            .overlay(
                Divider().frame(height: 1).background(Color.gray),
                alignment: .top
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        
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
                .foregroundColor(selectedTab == index ? .mainDarkGreen : .black.opacity(0.4))
            
            Text(title)
                .font(.ArialRoundedBold(size: 10))
                .foregroundColor(selectedTab == index ? .mainDarkGreen : .black.opacity(0.4))
        }
        .padding(.horizontal, 10)
        .padding(.top, 5)
        .onTapGesture {
            selectedTab = index
        }
    }
}

#Preview {
    TabViewBuilder()
}
