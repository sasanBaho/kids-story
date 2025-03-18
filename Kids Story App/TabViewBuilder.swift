//
//  SwiftUIView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-04.
//

import SwiftUI

struct TabViewBuilder: View {
    
    @State private var selectedTab = 0
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch selectedTab {
                case 0:
                    MyStoriesView()
                case 1:
                    Text("Most Liked")
                        .font(.largeTitle)
                case 2:
                    GenerateStoryView()
                case 3:
                    Text("Settings")
                        .font(.largeTitle)
                default:
                    Text("Most Liked")
                        .font(.largeTitle)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Custom TabBar
            HStack {
                TabButton(image: "books.vertical.fill", title: "My Stories", index: 0, selectedTab: $selectedTab)
                Spacer()
                TabButton(image: "heart.fill", title: "Most Liked", index: 1, selectedTab: $selectedTab)
                Spacer()
                TabButton(image: "book.pages.fill", title: "Create Story", index: 2, selectedTab: $selectedTab)
                Spacer()
                TabButton(image: "gearshape.fill", title: "Setting", index: 3, selectedTab: $selectedTab)
            }
            .frame(maxWidth: .infinity, maxHeight: 35)
            .padding(.top, 10)
            .background(Color.mainGreen.opacity(0.3))
            .overlay(
                Divider().frame(height: 1).background(Color.white),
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
                .foregroundColor(selectedTab == index ? .mainDarkBlue : .mainGreen)
            
            Text(title)
                .font(.caption2)
                .foregroundColor(selectedTab == index ? .mainDarkBlue : .mainGreen)
        }
        .padding(.horizontal)
        .padding(.top, 5)
        .onTapGesture {
            selectedTab = index
        }
    }
}

#Preview {
    TabViewBuilder()
}
