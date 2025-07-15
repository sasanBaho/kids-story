//
//  ReadStoryView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-09.
//

import SwiftUI
import AVFAudio
import RevenueCat
import RevenueCatUI

struct ReadStoryView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var audioCredits: AudioCreditsModel
    @Binding var isSubscribed: Bool
    
    @ObservedObject var viewModel: GenerateStoryViewModel
    @StateObject private var audioVM: ReadStoryViewModel
    
    @State var showPaywall = false
    @State private var isBookmarked: Bool?
    @State private var storyId: String = ""
    @State private var hasWatchedAd = false
    @State private var showShareSheet = false
    @State private var shareItems: [Any] = []

    var canPlay: Bool {
      isSubscribed || hasWatchedAd || audioCredits.freeAudioPlayCount > 0
    }
    
    let storyDescription: String
    let storyLanguage: String
        
    init(
        viewModel: GenerateStoryViewModel,
        storyDescription: String,
        storyLanguage: String,
        isBookmarked: Bool,
        storyId: String,
        isSubscribed: Binding<Bool>,
        audioCredits: AudioCreditsModel
    ) {
        self.viewModel = viewModel
        self.storyDescription = storyDescription
        self.storyLanguage = storyLanguage
        self.storyId = storyId
        self._isSubscribed = isSubscribed
        // initialize audioVM with the title/text that will be populated
        _isBookmarked   = State(initialValue: isBookmarked)
        
        let uid = try? AuthenticationManager.shared.getAuthenticatedUser().uid
        _audioVM = StateObject(wrappedValue: ReadStoryViewModel(
            storyVM: viewModel,
            isSubscribed: isSubscribed.wrappedValue,
            audioCredits: audioCredits,
            userId: uid
        ))
    }
    
    var fontSizeSelector: some View {
        HStack {
            Text("A").font(.system(size: 16)).foregroundStyle(.black.opacity(0.7))
            Slider(value: $audioVM.fontSize, in: 16...24, step: 4).tint(.mainLightGreen).frame(width: 70)
            Text("A").font(.system(size: 24)).foregroundStyle(.black.opacity(0.7))
        }
        .frame(maxWidth: 120)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                VStack {
                    if !isSubscribed {
                        Text("You have \(audioCredits.freeAudioPlayCount) free plays left")
                            .font(.caption)
                            .foregroundColor(.mainDarkGrey)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 5)
                            .background(audioCredits.freeAudioPlayCount == 0 ? .red.opacity(0.5) : Color.mainLightGreen.opacity(0.5))
                            .cornerRadius(8)
                        
                        if audioCredits.freeAudioPlayCount == 0 {
                            Text("Subscibe to unlimited plays")
                                .padding(.top, 8)
                                .font(.ArialRoundedBold(size: 12))
                                .foregroundStyle(.mainBlue)
                                .underline(true)
                                .onTapGesture {
                                    showPaywall = true
                                }
                        }
                    }
                }

                HStack {
                    Spacer()
                    CloseButton(action: {
                        dismiss()
                        audioVM.stopAudio()
                    })
                    .padding()
                }
            }
            .padding(.top, 16)
            
            // Top controls: Font Size & Dark Mode
            HStack {
                // Font size selector
                fontSizeSelector
                    .foregroundStyle(.gray)
                
                Spacer()
                
                // Light / Dark mood selector
                HStack {
                    Text(Image(systemName: "moon"))
                        .foregroundStyle(.black.opacity(0.86))
                        .font(.system(size: 16))
                        .padding(.trailing, 15)
                    
                    Toggle(isOn: $audioVM.isLightMode) {
                        Text("")
                    }
                    .toggleStyle(CustomToggleStyle(isOn: $audioVM.isLightMode, text: Text("")))
                    .frame(maxWidth: 0, alignment: .center)
                    
                    Text(Image(systemName: "sun.max"))
                        .foregroundStyle(.black.opacity(0.8))
                        .font(.system(size: 20))
                        .padding(.leading, 20)
                }
                .frame(maxWidth: 100)
            }
            .padding(.horizontal)
            
            VStack(alignment: .leading) {
                
                // STORY TITLE
                Text(viewModel.storyTitle)
                    .font(.ArialRoundedBold(size: 24))
                    .foregroundStyle(Color.mainBlue)
                    .fontWeight(.bold)
                    .padding(.top, 10)
                    .padding(.horizontal, 30)
                    .lineLimit(2)
                
                // STORY TEXT
                ScrollView {
                    if viewModel.isLoading {
                        // show spinner until the network call finishes
                        LoadingView()
                    } else {
                        Text(viewModel.storyText)
                            .font(.ArialRounded(size: audioVM.fontSize))
                            .foregroundStyle(audioVM.isLightMode ? .black : .white)
                            .padding()
                            .padding(.bottom, 30)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(audioVM.isLightMode ? Color.black : Color.clear, lineWidth: 1)
                )
                .background(audioVM.isLightMode ? .clear : .black.opacity(0.8))
                .cornerRadius(10)
                .padding(.horizontal)
                
            }
            
            // Bottom Controls
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(.mainBlue)
                    .frame(maxWidth: .infinity, maxHeight: 50)
                
                HStack {
                    
                    // Voice selector button
                    Menu {
                        ForEach(BGMusicType.allCases, id: \.self) { music in
                            Button {
                                audioVM.bgMusic = music
                                audioVM.stopBackgroundMusic()
                                audioVM.playBackgroundMusic()
                            } label: {
                                HStack {
                                    Text(music.displayName)
                                    Spacer()
                                    if audioVM.bgMusic == music {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "music.note")
                            .font(.system(size: 28))
                            .foregroundStyle(.white)
                    }
                    .padding(.leading, 15)
                    .padding(.trailing, 5)
                    
                    // Background music play/stop button
                    Button(action: {
                        if audioVM.isPlayingBGM {
                            audioVM.stopBackgroundMusic()
                        } else {
                            audioVM.playBackgroundMusic()
                        }
                    }) {
                        Image(systemName: audioVM.isPlayingBGM ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(.white)
                    }
                    
                    Spacer()
                    
                    // PLAY BUTTON
                    Button {
                        if canPlay || audioVM.isPlaying {
                            audioVM.togglePlayback()
                        } else {
                            showPaywall = true
                        }
                        
                    } label: {
                        if audioVM.isAudioLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Image(systemName: audioVM.isPlaying
                                  ? "pause.rectangle"
                                  : "play.rectangle")
                            .font(.system(size: 40))
                            .foregroundStyle(.mainLightGreen)
                        }
                    }
                    .disabled(viewModel.isLoading)
                    
                    Spacer()
                    
                    // SHARE BUTTON
                    Button(action: {
                        shareStory()
                    }) {
                        Image(systemName: "arrowshape.turn.up.right")
                            .foregroundStyle(.white)
                            .font(.system(size: 28))
                    }
                    .disabled(viewModel.isLoading)
                    
                    // BOOKMARK BUTTON
                    Button(action: {
                        Task {
                            if isBookmarked ?? false {
                                guard !storyId.isEmpty else {
                                    print("No storyId to delete")
                                    return
                                }
                                do {
                                    try await audioVM.deleteStoryFromFirestore(storyId, audioURL: viewModel.audioURL)
                                    isBookmarked = false
                                } catch {
                                    print("Failed to delete story: \(error.localizedDescription)")
                                }
                            } else {
                                do {
                                    let newId = try await audioVM.saveStoryToFirestore(
                                        storyText: viewModel.storyText,
                                        storyTitle: viewModel.storyTitle,
                                        storyLanguage: storyLanguage,
                                        storyDescription: storyDescription
                                    )
                                    storyId = newId
                                    isBookmarked = true
                                } catch {
                                    print("Error saving story: \(error.localizedDescription)")
                                }
                            }
                            NotificationCenter.default.post(name: .newStoryAdded, object: nil)
                        }
                    })
                    {
                        Image(systemName: isBookmarked ?? false ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 25))
                            .foregroundStyle(.white)
                    }
                    .padding(.trailing, 15)
                    .padding(.leading, 5)
                    .disabled(viewModel.isLoading)
                }
            }
            .padding(.horizontal)
            .offset(x: 0, y: -35)
            
            VStack {
                Slider(
                    value: $audioVM.audioProgress,
                    in: 0...audioVM.audioDuration,
                    onEditingChanged: { editing in
                        if !editing {
                            audioVM.seek(to: audioVM.audioProgress)
                        }
                    }
                )
                .tint(.mainLightGreen)
                
                HStack {
                    Text(audioVM.audioProgress.formattedTime)
                        .font(.caption)
                        .foregroundStyle(.gray)
                    Spacer()
                    Text(audioVM.audioDuration.formattedTime)
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
                .padding(.horizontal, 5)
            }
            .padding(.horizontal)
            .offset(x: 0, y: -35)
            
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(
                displayCloseButton: true
            )
        }
        .onDisappear {
            audioVM.stopAudio()
            audioVM.stopBackgroundMusic()
            hasWatchedAd = false
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: shareItems)
        }
    }
    
    func shareStory() {
        var items: [Any] = []
        
        let fullText = """
            *** \(viewModel.storyTitle) ***
            
            \(viewModel.storyText)
            
            *** Generated by Kids Story App ***
            """
        
        items.append(fullText)

        
        if let appStoreURL = URL(string: "https://apps.apple.com/app/6747875001") {
            items.append(appStoreURL)
        }
        
        shareItems = items
        showShareSheet = true
    }
    
}
