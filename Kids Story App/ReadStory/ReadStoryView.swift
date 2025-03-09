import SwiftUI
import AVFoundation

struct ReadStoryView: View {
    @State private var fontSize: CGFloat = 18
    @State private var isDarkMode = false
    @State private var isLiked = false
    @State private var isPlaying = false
    @State private var selectedVoice = "Woman"
    
    private let synthesizer = AVSpeechSynthesizer() // Create an instance of AVSpeechSynthesizer
    private var player: AVAudioPlayer?
    
    let storyTitle = "Story title"
    let storyText: String
    
    public init(storyText: String) { // Add public initializer
        self.storyText = storyText
    }
    
    var body: some View {
        NavigationStack {
            
            VStack(spacing: 16) {
                // Top controls: Font Size & Dark Mode
                HStack {
                    fontSizeSelector
                    Spacer()
                    Toggle("", isOn: $isDarkMode)
                        .toggleStyle(SwitchToggleStyle())
                        .labelsHidden()
                }
                .padding(.horizontal)
                
                // Story Title
                Text(storyTitle)
                    .font(.title)
                    .fontWeight(.bold)
                    .padding(.top, 10)
                
                // Story Text Box
                ScrollView {
                    Text(storyText)
                        .font(.system(size: fontSize))
                        .padding()
                }
                .frame(maxWidth: .infinity)
                .background(Color(UIColor.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
                
                // Bottom Controls
                HStack {
                    Button(action: shareStory) {
                        Image(systemName: "arrowshape.turn.up.right.fill")
                            .foregroundColor(.mainDarkGreen)
                    }
                    
                    Spacer()
                    
                    PageIndicator()
                    
                    Spacer()
                    
                    Button(action: {
                        isLiked.toggle()
                    }) {
                        Image(systemName: isLiked ? "heart.fill" : "heart")
                            .foregroundColor(isLiked ? .mainDarkGreen : .gray)
                    }
                }
                .padding(.horizontal)
                
                // Play Button and Voice Selector
                HStack {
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
                            .foregroundColor(.mainDarkGreen)
                    }
                    
                    Menu {
                        Button("Woman") { selectedVoice = "Woman" }
                        Button("Man") { selectedVoice = "Man" }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.title)
                            .foregroundColor(.mainDarkGreen)
                    }
                }
                .padding(.bottom, 20)
            }
            .preferredColorScheme(isDarkMode ? .dark : .light)
            .padding(.top, 20)
        }
    }
        
        var fontSizeSelector: some View {
            HStack(spacing: 8) {
                Button("A−") { fontSize = 14 }
                Circle().fill(Color.mainDarkGreen).frame(width: 6, height: 6)
                Button("A") { fontSize = 18 }
                Circle().fill(Color.mainDarkGreen).frame(width: 6, height: 6)
                Button("A+") { fontSize = 24 }
            }
            .foregroundColor(.mainDarkGreen)
        }
        
        struct PageIndicator: View {
            var body: some View {
                HStack(spacing: 4) {
                    Circle().fill(Color.mainDarkGreen).frame(width: 6, height: 6)
                    Circle().fill(Color.gray).frame(width: 6, height: 6)
                    Circle().fill(Color.gray).frame(width: 6, height: 6)
                }
            }
        }
        
        func shareStory() {
            // Implement share functionality
        }
        
        private func playStory() {
            let utterance = AVSpeechUtterance(string: storyText)
            utterance.rate = 0.5
            utterance.voice = voiceForSelectedVoice()
            synthesizer.speak(utterance)
        }
        
        private func stopStory() {
            synthesizer.stopSpeaking(at: .immediate)
        }
        
        private func voiceForSelectedVoice() -> AVSpeechSynthesisVoice? {
            switch selectedVoice {
            case "Woman":
                return AVSpeechSynthesisVoice(language: "en-US") // Default female voice
            case "Man":
                // Find a suitable male voice identifier
                let voices = AVSpeechSynthesisVoice.speechVoices()
                if let maleVoice = voices.first(where: { $0.identifier.contains("com.apple.ttsbundle.Daniel-compact") }) {
                    return maleVoice
                } else {
                    return AVSpeechSynthesisVoice(language: "en-GB") // Fallback male voice
                }
            default:
                return nil
            }
        }
}
