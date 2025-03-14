//
//  ReadStoryView2.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-09.
//

import SwiftUI

struct ReadStoryView: View {
    @Environment(\.dismiss) var dismiss
    @State private var fontSize: CGFloat = 18
    @State private var isDarkMode = false
    @State private var isLiked = false
    @State private var isBookmarked  = false
    @State private var isPlaying = false
    @State private var selectedVoice = "Woman"

    let storyTitle: String
    let storyText: String
    
    public init(storyText: String, storyTitle: String) {
        self.storyText = storyText
        self.storyTitle = storyTitle
    }
    
    var body: some View {            
            VStack(spacing: 16) {
                
                //Close Button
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
                        
                        Toggle(isOn: $isDarkMode) {
                        }
                        .toggleStyle(CustomToggleStyle(isOn: $isDarkMode, text: Text("")))
                        .frame(maxWidth: 0, alignment: .center)
                        
                        Text(Image(systemName: "lightswitch.off.fill"))
                            .foregroundStyle(.black.opacity(0.8))
                            .font(.system(size: 20))
                            .padding(.leading, 20)
                    }
                    .frame(maxWidth: 90)
                    
                }
                .padding(.horizontal)
                
                VStack (alignment: .leading){
                    Text(storyTitle)
                        .font(.custom("Arial Rounded MT Bold", size: 22))
                        .foregroundStyle(Color.mainDarkBlue)
                        .fontWeight(.bold)
                        .padding(.top, 10)
                        .padding(.horizontal, 30)
                    
                    ScrollView {
                        Text(storyText)
                            .font(.custom("Arial Rounded MT", size: fontSize))
                            .foregroundStyle(!isDarkMode ? .black : .white)
                            .padding()
                        
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(!isDarkMode ? Color.black : Color.clear, lineWidth: 1)
                    )
                    .background(!isDarkMode ? .clear : .black.opacity(0.8))
                    .cornerRadius(10)
                    .padding(.horizontal)
                }
                
                // Bottom Controls
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(.mainDarkBlue)
                        .frame(maxWidth: .infinity, maxHeight: 40)

                    
                    HStack (alignment: .center){
                        Button(action: shareStory) {
                            Image(systemName: "arrowshape.turn.up.right.fill")
                                .foregroundColor(.white)
                                .font(.system(size: 25))
                        }
                        .padding(.horizontal, 10)
                        
                        Menu {
                            Button("Woman") { selectedVoice = "Woman" }
                            Button("Man") { selectedVoice = "Man" }
                        } label: {
                            Image(systemName: "speaker.wave.2.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            isPlaying.toggle()
                            if isPlaying {
                                playStory()
                            } else {
                                stopStory()
                            }
                        }) {
                            Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(.mainOrange)
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            isBookmarked.toggle()
                        }) {
                            Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                                .foregroundColor(isLiked ? .white : .white)
                                .font(.system(size: 24))
                        }
                        
                        Button(action: {
                            isLiked.toggle()
                        }) {
                            Image(systemName: isLiked ? "heart.fill" : "heart")
                                .foregroundColor(isLiked ? .white : .white)
                                .font(.system(size: 24))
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
                Text("A")
                    .font(.custom("Arial Rounded MT Bold", size: 16))
                    .foregroundColor(.black.opacity(0.8))
                Slider (
                    value: Binding(
                        get: { Double(fontSize) },
                        set: { fontSize = Double(Int($0)) }
                    ),
                    in: 16...24,
                    step: 4
                )
                .tint(.mainOrange)
                .frame(width: 70)
                
                Text("A")
                    .font(.custom("Arial Rounded MT Bold", size: 24))
                    .foregroundColor(.black.opacity(0.8))
            }
            .frame(maxWidth: 120)
        }
        func shareStory() {
            // Implement share functionality
        }
        
        private func playStory() {
//            let utterance = AVSpeechUtterance(string: storyText)
//            utterance.rate = 0.5
//            utterance.voice = voiceForSelectedVoice()
//            synthesizer.speak(utterance)
        }
        
        private func stopStory() {
            //synthesizer.stopSpeaking(at: .immediate)
        }
        
//        private func voiceForSelectedVoice() -> AVSpeechSynthesisVoice? {
//            switch selectedVoice {
//            case "Woman":
//                return AVSpeechSynthesisVoice(language: "en-US") // Default female voice
//            case "Man":
//                // Find a suitable male voice identifier
//                let voices = AVSpeechSynthesisVoice.speechVoices()
//                if let maleVoice = voices.first(where: { $0.identifier.contains("com.apple.ttsbundle.Daniel-compact") }) {
//                    return maleVoice
//                } else {
//                    return AVSpeechSynthesisVoice(language: "en-GB") // Fallback male voice
//                }
//            default:
//                return nil
//            }
//        }
}


#Preview {
    ReadStoryView(storyText: "Once upon a time ...", storyTitle: "Title")
}
