//
//  SwiftUIView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-04.
//

import SwiftUI

enum Tab: Int, CaseIterable, Identifiable {
    case home
    case search
    case favorites
    case profile

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .home: return "Home"
        case .search: return "Search"
        case .favorites: return "Favorites"
        case .profile: return "Profile"
        }
    }

    var iconName: String {
        switch self {
        case .home: return "house"
        case .search: return "magnifyingglass"
        case .favorites: return "heart"
        case .profile: return "person.crop.circle"
        }
    }
}

struct TabViewBuilder: View {
    
    @State private var selectedTab: Tab = .home

        var body: some View {
            TabView(selection: $selectedTab) {
                GenerateStoryView()
                    .tabItem {
                        Label(Tab.home.title, systemImage: Tab.home.iconName)
                    }
                    .tag(Tab.home)
                ReadStoryView(storyText: "Once upon a time ...")
                    .tabItem {
                        Label(Tab.favorites.title, systemImage: Tab.favorites.iconName)
                    }
                    .tag(Tab.favorites)
            }
            .tint(Color(.mainDarkGreen))
            .tabViewStyle(.automatic)
          
        }
}

#Preview {
    TabViewBuilder()
}
