//
//  ReadStoryView2.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-09.
//

import SwiftUI
import AVFAudio

struct ReadStoryView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel: ReadStoryViewModel
    @State private var isBookmark: Bool?
    @State private var storyId: String = ""
    @Binding var isLoading: Bool
    
    let storyTitle: String
    let storyText: String
    let storyLanguage: String
    let storyDescription: String
    
    let voice: OpenAITTS.VoiceType
    
    init(storyId: String,
         storyText: String,
         storyTitle: String,
         storyLanguage: String,
         storyDescription: String,
         isBookmark: Bool,
         voice: OpenAITTS.VoiceType,
         isLoading: Binding<Bool>)
    {
        self.storyId = storyId
        self.storyText = storyText
        self.storyTitle = storyTitle
        self.storyLanguage = storyLanguage
        self.storyDescription = storyDescription
        self.isBookmark = isBookmark
        self.voice = voice
        self._isLoading = isLoading
        self._viewModel = StateObject(
            wrappedValue: ReadStoryViewModel(storyId: storyId, storyText: storyText, storyTitle: storyTitle, voice: voice)
        )
    }
    
    var fontSizeSelector: some View {
        HStack {
            Text("A").font(.system(size: 16)).foregroundColor(.black.opacity(0.7))
            Slider(value: $viewModel.fontSize, in: 16...24, step: 4).tint(.mainYellow).frame(width: 70)
            Text("A").font(.system(size: 24)).foregroundColor(.black.opacity(0.7))
        }
        .frame(maxWidth: 120)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Close Button
            HStack {
                Spacer()
                CloseButton(action: {
                    dismiss()
                    viewModel.stopAudio()
                })
                .padding()
            }
            
            // Top controls: Font Size & Dark Mode
            HStack {
                // Font size selector
                fontSizeSelector
                    .foregroundStyle(.gray)
                
                Spacer()
                
                // Light / Dark mood selector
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
                
                // STORY TITLE
                Text(storyTitle)
                    .font(.ArialRoundedBold(size: 24))
                    .foregroundStyle(Color.mainDarkBlue)
                    .fontWeight(.bold)
                    .padding(.top, 10)
                    .padding(.horizontal, 30)
                
                // STORY TEXT
                ScrollView {
                    if isLoading {
                        // show spinner until the network call finishes
                        ProgressView()
                            .progressViewStyle(.circular)
                            .frame(maxWidth: .infinity, minHeight: 200)
                    } else {
                        Text(storyText)
                            .font(.ArialRounded(size: viewModel.fontSize))
                            .foregroundStyle(!viewModel.isDarkMode ? .black : .white)
                            .padding()
                    }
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
                    
                    // Voice selector button
                    Menu {
                        ForEach(OpenAITTS.VoiceType.allCases, id: \.self) { voice in
                            Button(voice.displayName) {
                                viewModel.voice = voice
                            }
                        }
                    } label: {
                        Image(systemName: "speaker.wave.2.circle")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                    }
                    .padding(.leading, 15)
                    .padding(.trailing, 5)
                    
                    // STOP BUTTON
                    Button(action: { viewModel.stopAudio() }) {
                        Image(systemName: "stop.circle")
                            .font(.system(size: 28))
                            .foregroundStyle(.white)
                    }
                    
                    Spacer()
                    
                    // PLAY BUTTON
                    Button(action: {
                        if viewModel.playerReady {
                            viewModel.togglePlayback()
                        }
                    }) {
                        Image(systemName: viewModel.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.mainLightGreen)
                        
                    }
                    
                    Spacer()
                    
                    Button(action: { }) {
                        Image(systemName: "arrowshape.turn.up.right.circle")
                            .foregroundColor(.white)
                            .font(.system(size: 28))
                    }
                    
                    Button(action: {
                        Task {
                            if isBookmark ?? false {
                                guard !storyId.isEmpty else {
                                    print("No storyId to delete")
                                    return
                                }
                                do {
                                    try await viewModel.deleteStoryFromFirestore(storyId)
                                    isBookmark = false
                                } catch {
                                    print("Failed to delete story: \(error.localizedDescription)")
                                }
                            } else {
                                do {
                                    let newId = try await viewModel.saveStoryToFirestore(
                                        storyText: storyText,
                                        storyTitle: storyTitle,
                                        storyLanguage: storyLanguage,
                                        storyDescription: storyDescription
                                    )
                                    storyId = newId
                                    isBookmark = true
                                } catch {
                                    print("Error saving story: \(error.localizedDescription)")
                                }
                            }
                            NotificationCenter.default.post(name: .newStoryAdded, object: nil)
                        }
                    })
 {
                        Image(systemName: isBookmark ?? false ? "bookmark.circle.fill" : "bookmark.circle")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                    }
                    .padding(.trailing, 15)
                    .padding(.leading, 5)
                }
            }
            .padding(.horizontal)
            .offset(x: 0, y: -35)
        }
        .onAppear {
            if !viewModel.playerReady && viewModel.audioPlayer == nil {
                //viewModel.prepareAudio()
            }
        }
        .onDisappear {
            viewModel.stopAudio()
        }
    }
}
