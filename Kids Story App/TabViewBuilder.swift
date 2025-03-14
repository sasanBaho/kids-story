//
//  SwiftUIView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-04.
//

import SwiftUI

struct TabViewBuilder: View {
    
    @State private var selectedTab = 2
    
    var body: some View {
        VStack {
            ZStack {
                switch selectedTab {
                case 0:
                    MyStories()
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
            .frame(maxWidth: .infinity)
            .background()
            .overlay(
                Divider().frame(height: 1).background(Color.mainDarkBlue),
                alignment: .top
            )
        }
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
                .foregroundColor(selectedTab == index ? .mainDarkBlue : .gray)
            
            Text(title)
                .font(.caption2)
                .foregroundColor(selectedTab == index ? .mainDarkBlue : .gray)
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
