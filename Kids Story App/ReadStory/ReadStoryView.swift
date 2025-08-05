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
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    
    @ObservedObject var viewModel: GenerateStoryViewModel
    @StateObject private var audioVM: ReadStoryViewModel
    
    @State var showPaywall = false
    @State private var isBookmarked: Bool?
    @State private var storyId: String = ""
    @State private var showShareSheet = false
    @State private var shareItems: [Any] = []

    var canPlay: Bool {
        subscriptionManager.isSubscribed || audioCredits.freeAudioPlayCount > 0
    }
    
    let storyDescription: String
    let storyLanguage: String
        
    init(
        viewModel: GenerateStoryViewModel,
        storyDescription: String,
        storyLanguage: String,
        isBookmarked: Bool,
        storyId: String,
        audioCredits: AudioCreditsModel,
        subscriptionManager: SubscriptionManager
    ) {
        self.viewModel = viewModel
        self.storyDescription = storyDescription
        self.storyLanguage = storyLanguage
        self.storyId = storyId
        // initialize audioVM with the title/text that will be populated
        _isBookmarked   = State(initialValue: isBookmarked)
        
        let uid = try? AuthenticationManager.shared.getAuthenticatedUser().uid
        _audioVM = StateObject(wrappedValue: ReadStoryViewModel(
            storyVM: viewModel,
            subscriptionManager: subscriptionManager,
            audioCredits: audioCredits,
            userId: uid
        ))
    }
    
    var fontSizeSelector: some View {
        HStack {
            Text("A").font(.system(size: 16)).foregroundStyle(.mainBlack.opacity(0.7))
            Slider(value: $audioVM.fontSize, in: 16...24, step: 4).tint(.mainYellow).frame(width: 70)
            Text("A").font(.system(size: 24)).foregroundStyle(.mainBlack.opacity(0.7))
        }
        .frame(maxWidth: 120)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                FreeAudioCounter(isSubscribed: subscriptionManager.isSubscribed, showPaywall: $showPaywall)

                HStack {
                    Spacer()
                    CloseButton(action: {
                        dismiss()
                        audioVM.stopAudio()
                    })
                    .padding()
                }
            }
            
            // Top controls: Font Size & Dark Mode
            HStack {
                // Font size selector
                fontSizeSelector
                    .foregroundStyle(.gray)
                
                Spacer()
                
                // Light / Dark mood selector
                HStack {
                    Text(Image(systemName: "moon"))
                        .foregroundStyle(.mainBlack.opacity(0.86))
                        .font(.system(size: 16))
                        .padding(.trailing, 15)
                    
                    Toggle(isOn: $audioVM.isLightMode) {
                        Text("")
                    }
                    .toggleStyle(CustomToggleStyle(isOn: $audioVM.isLightMode, text: Text("")))
                    .frame(maxWidth: 0, alignment: .center)
                    .disabled(viewModel.isLoading)
                    
                    Text(Image(systemName: "sun.max"))
                        .foregroundStyle(.mainBlack.opacity(0.8))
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
                            .foregroundStyle(audioVM.isLightMode ? .mainBlack.opacity(0.7) : .mainWhite)
                            .lineSpacing(4)
                            .padding()
                            .padding(.bottom, 30)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(audioVM.isLightMode ? .mainWhite : .mainBlack.opacity(0.8))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(audioVM.isLightMode ? Color.mainBlack.opacity(0.5) : Color.clear, lineWidth: 0.5)
                )
                .padding(.horizontal)
                
            }
            
            // Bottom Controls
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(.mainBlue)
                    .frame(maxWidth: .infinity, maxHeight: 50)
                
                HStack {
                    
                    // Background Music selector button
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
                            .foregroundStyle(.mainWhite)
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
                            .foregroundStyle(.mainWhite)
                    }
                    
                    Spacer()
                    
                    // PLAY BUTTON
                    Button {
                        if canPlay || audioVM.isPlaying || viewModel.audioURL?.isEmpty == false {
                            audioVM.togglePlayback()
                        } else {
                            showPaywall = true
                        }
                        
                    } label: {
                        if audioVM.isAudioLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .mainWhite))
                        } else {
                            Image(systemName: audioVM.isPlaying
                                  ? "pause.rectangle"
                                  : "play.rectangle")
                            .font(.system(size: 40))
                            .foregroundStyle(.mainYellow)
                        }
                    }
                    .disabled(viewModel.isLoading)
                    
                    Spacer()
                    
                    // SHARE BUTTON
                    Button(action: {
                        shareStory()
                    }) {
                        Image(systemName: "arrowshape.turn.up.right")
                            .foregroundStyle(.mainWhite)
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
                            .foregroundStyle(.mainWhite)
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
                .tint(.mainYellow)
                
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
        .background(Color.mainLightGrey.opacity(0.1))
        .sheet(isPresented: $showPaywall) {
            PaywallView(
                displayCloseButton: true
            )
        }
        .onDisappear {
            audioVM.stopAudio()
            audioVM.stopBackgroundMusic()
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
            
            *** + \(NSLocalizedString("generated_by_app", comment: "")) + ***
            """
        
        items.append(fullText)

        
        if let appStoreURL = URL(string: "https://apps.apple.com/app/6747875001") {
            items.append(appStoreURL)
        }
        
        shareItems = items
        showShareSheet = true
    }
    
}
