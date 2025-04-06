//
//  ContentView.swift
//  test-deepseek
//
//  Created by Sasan Baho on 2025-04-05.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = StoryViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    Text("AI Storyteller")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.blue)
                    
                    // Input Field
                    TextField("Enter a story idea...", text: $viewModel.userInput)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding()
                    
                    // Voice Picker
                    Picker("Voice", selection: $viewModel.selectedVoice) {
                        ForEach(OpenAITTS.VoiceType.allCases, id: \.self) { voice in
                            Text(voice.rawValue.capitalized)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    
                    // Control Buttons
                    HStack {
                        Button(action: { Task { await viewModel.generateStory() } }) {
                            Label("Generate", systemImage: "wand.and.stars")
                        }
                        .disabled(viewModel.isLoading)
                        
                        Button(action: viewModel.togglePlayback) {
                            Label(viewModel.isPlaying ? "Pause" : "Play",
                                  systemImage: viewModel.isPlaying ? "pause.fill" : "play.fill")
                        }
                        .disabled(!viewModel.playerReady || viewModel.generatedStory.isEmpty)
                        
                        Button(action: viewModel.stopAudio) {
                            Label("Stop", systemImage: "stop.fill")
                        }
                        .disabled(!viewModel.playerReady)
                    }
                    .buttonStyle(.bordered)
                    
                    // Story Display
                    if !viewModel.generatedStory.isEmpty {
                        Text(viewModel.generatedStory)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(10)
                    }
                    
                    // Status View
                    VStack {
                        if viewModel.isLoading {
                            ProgressView()
                            Text("Generating story...")
                        }
                        
                        if viewModel.playerReady && !viewModel.isLoading {
                            Text("Audio ready to play")
                                .foregroundStyle(.green)
                        }
                    }
                }
                .padding()
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }
}
