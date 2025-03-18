//
//  ReadStoryView2.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-09.
//

import SwiftUI

struct ReadStoryView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = ReadStoryViewModel()
    
    let storyTitle: String
    let storyText: String
    let storyId: String
    
    var body: some View {
        VStack(spacing: 16) {
            // Close Button
            HStack {
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.black.opacity(0.8))
                        .padding()
                }
            }
            
            // Top controls: Font Size & Dark Mode
            HStack {
                fontSizeSelector
                    .foregroundStyle(.gray)
                
                Spacer()
                
                HStack {
                    Text(Image(systemName: "lightswitch.off"))
                        .foregroundStyle(.black.opacity(0.8))
                        .font(.system(size: 20))
                        .padding(.trailing, 15)
                    
                    Toggle(isOn: $viewModel.isDarkMode) {
                        Text("")
                    }
                    .toggleStyle(CustomToggleStyle(isOn: $viewModel.isDarkMode, text: Text("")))
                    .frame(maxWidth: 0, alignment: .center)
                    
                    Text(Image(systemName: "lightswitch.off.fill"))
                        .foregroundStyle(.black.opacity(0.8))
                        .font(.system(size: 20))
                        .padding(.leading, 20)
                }
                .frame(maxWidth: 90)
            }
            .padding(.horizontal)
            
            VStack(alignment: .leading) {
                Text(storyTitle)
                    .font(.custom("Arial Rounded MT Bold", size: 22))
                    .foregroundStyle(Color.mainDarkBlue)
                    .fontWeight(.bold)
                    .padding(.top, 10)
                    .padding(.horizontal, 30)
                
                ScrollView {
                    Text(storyText)
                        .font(.custom("Arial Rounded MT", size: viewModel.fontSize))
                        .foregroundStyle(!viewModel.isDarkMode ? .black : .white)
                        .padding()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(!viewModel.isDarkMode ? Color.black : Color.clear, lineWidth: 1)
                )
                .background(!viewModel.isDarkMode ? .clear : .black.opacity(0.8))
                .cornerRadius(10)
                .padding(.horizontal)
            }
            
            // Bottom Controls
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(.mainDarkBlue)
                    .frame(maxWidth: .infinity, maxHeight: 40)
                
                HStack {
                    Button(action: { viewModel.shareStory() }) {
                        Image(systemName: "arrowshape.turn.up.right.fill")
                            .foregroundColor(.white)
                            .font(.system(size: 25))
                    }
                    .padding(.horizontal, 10)
                    
                    Menu {
                        Button("Woman") { viewModel.selectedVoice = "Woman" }
                        Button("Man") { viewModel.selectedVoice = "Man" }
                    } label: {
                        Image(systemName: "speaker.wave.2.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Button(action: { viewModel.togglePlay() }) {
                        Image(systemName: viewModel.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.mainGreen)
                    }
                    
                    Spacer()
                    
                    Button(action: { viewModel.toggleBookmark() }) {
                        Image(systemName: viewModel.isBookmarked ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                    }
                    
                    Button(action: { Task { await viewModel.toggleLike() } }) {
                        Image(systemName: viewModel.isLiked ? "heart.fill" : "heart")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 10)
                }
            }
            .padding(.horizontal)
            .offset(x: 0, y: -35)
        }
        
    }
    
    var fontSizeSelector: some View {
        HStack {
            Text("A").font(.system(size: 16)).foregroundColor(.black.opacity(0.8))
            Slider(value: $viewModel.fontSize, in: 16...24, step: 4).tint(.mainGreen).frame(width: 70)
            Text("A").font(.system(size: 24)).foregroundColor(.black.opacity(0.8))
        }
        .frame(maxWidth: 120)
    }
}


#Preview {
    ReadStoryView(storyTitle: "Title", storyText: "Once upon a time ...", storyId: "")
}
