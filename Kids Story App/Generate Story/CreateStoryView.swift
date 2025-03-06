//
//  CreateStoryView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-05.
//

import SwiftUI

struct CreateStoryView: View {
    @StateObject var viewModel = GenerateStoryViewModel()
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var showStoryView = false
    
    @State private var imageOpacity: Double = 0
    @State private var rectangleOpacity: Double = 0
    @State private var rectangleOffset: CGFloat = 100
    @State private var showKidsInfoElements = true
    
    @StateObject private var storyGenerator = StoryGenerator()
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    Image("mother-kids")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width)
                        .clipped()
                        .opacity(imageOpacity)
                        .onAppear {
                            withAnimation(.easeInOut(duration: 1.5).delay(0.3)) {
                                imageOpacity = 1.0
                            }
                        }
                    
                    ZStack {
                        VStack {
                            RoundedRectangle(cornerRadius: 35)
                                .fill(Color.white)
                                .frame(minHeight: geometry.size.height - (geometry.size.width * (9 / 16)))
                                .offset(y: -(geometry.size.width * (2 / 16)) + rectangleOffset)
                                .opacity(rectangleOpacity)
                                .shadow(color: .black, radius: 15)
                                .onAppear {
                                    withAnimation(.easeInOut(duration: 1.0).delay(0.1)) { rectangleOpacity = 1.0
                                        rectangleOffset = 0
                                    }
                                }
                        }
                        VStack {
                            Text("Create Story")
                                .font(.custom("Marker Felt", size: 38))
                                .font(.system(.body, design: .rounded))
                                .fontWeight(.heavy)
                                .bold()
                                .foregroundColor(Color(.mainDarkGreen))
                                .padding(.top)
                            
                            if showKidsInfoElements {
                                KidsInfoFields(storyGenerator: storyGenerator)
                            } else {
                                StoryDescrptionFields(storyGenerator: storyGenerator)
                            }
                            
                            RoundedButton(
                                title: showKidsInfoElements ? "Next" : "Generate Story",
                                backgroundColor: .mainDarkGreen,
                                shadowColor: .mainDarkGreen.opacity(0.2),
                                textColor: .mainOrange
                            ) {
                                withAnimation {
                                    if showKidsInfoElements {
                                        showKidsInfoElements.toggle()
                                    } else {
                                        viewModel.sendMessage(userMessage: storyGenerator.prompt)
                                        showStoryView = true
                                    }
                                    
                                }
                            }
                            .padding(.vertical)
                            
                            Text("You have been used 3 out of 5 story generating.")
                                .font(.caption)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                                .opacity(showKidsInfoElements ? 0 : 1)
                            
                            Spacer()
                        }
                        .padding(.horizontal, 50)
                        .offset(y: -(geometry.size.width * (2 / 16)) + rectangleOffset)
                        .opacity(rectangleOpacity)
                    }
                }
                .edgesIgnoringSafeArea(.top)
            }
            .alert(isPresented: $showErrorAlert) {
                Alert(title: Text("Error"), message: Text(errorMessage), dismissButton: .default(Text("OK")))
            }
            .onReceive(viewModel.errorPublisher) { error in
                errorMessage = error.localizedDescription
                showErrorAlert = true
            }
            .navigationDestination(isPresented: $showStoryView) {
                ReadStoryView(storyText: viewModel.storyText)
            }
        }
        .onTapGesture {
            // Dismiss the keyboard
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
    
}

#Preview {
    CreateStoryView()
}

