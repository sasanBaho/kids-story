//
//  CreateStoryView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-05.
//

import SwiftUI

struct CreateStoryView: View {
    @State private var imageOpacity: Double = 0
    @State private var rectangleOpacity: Double = 0
    @State private var rectangleOffset: CGFloat = 100
    
    @StateObject private var storyGenerator = StoryGenerator()
    
    var body: some View {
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
                    RoundedRectangle(cornerRadius: 35)
                        .fill(Color.mainRed)
                        .frame(height: geometry.size.height - (geometry.size.width * (9 / 16)))
                        .offset(y: -(geometry.size.width * (2 / 16)) + rectangleOffset)
                        .opacity(rectangleOpacity)
                        .shadow(color: .black, radius: 15)
                        .onAppear {
                            withAnimation(.easeInOut(duration: 1.0).delay(0.1)) { rectangleOpacity = 1.0
                                rectangleOffset = 0
                            }
                        }
                    VStack {
                        Text("Create Story")
                            .font(.custom("Marker Felt", size: 38))
                            .font(.system(.body, design: .rounded))
                            .fontWeight(.heavy)
                            .bold()
                            .foregroundColor(Color(.mainLightYellow))
                            .padding(.top)
                        
                        TextField("Kids name", text: $storyGenerator.kidsName)
                            .font(.custom("Arial Rounded MT Bold", size: 22))
                            .frame(height: 20)
                            .foregroundStyle(Color(.mainDarkGreen))
                            .padding()
                            .background(Color(.mainLightYellow))
                            .cornerRadius(15)
                            .autocorrectionDisabled()
                            .opacity(storyGenerator.useKidsName ? 1 : 0.5)
                            .disabled(!storyGenerator.useKidsName)
                        
                        Toggle(isOn: $storyGenerator.useKidsName) {
                            }
                            .toggleStyle(CustomToggleStyle(isOn: $storyGenerator.useKidsName))
                            .padding(.vertical)
                        
                        HStack {
                            Text("Age:")
                                .font(.custom("Arial Rounded MT Bold", size: 16))
                                .foregroundStyle(Color(.mainLightYellow))
                            
                            Spacer()
                            
                            CustomSegmentedPicker(selection: $storyGenerator.kidsAge, items: AgeRange.allCases) { age in
                                Text(age.rawValue)
                                    .font(.custom("Arial Rounded MT Bold", size: 16))
                            }
                            .padding(.vertical)
                        }
                        
                        TextField("Story description",text: $storyGenerator.storyDescription)
                            .frame(minHeight: 100)
                            .font(.custom("Arial Rounded MT Bold", size: 16))
                            .foregroundStyle(Color(.mainLightYellow))
                            .padding(.vertical)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 50)
                    .offset(y: -(geometry.size.width * (2 / 16)) + rectangleOffset)
                    .opacity(rectangleOpacity)
                }
            }
            .edgesIgnoringSafeArea(.top)
        }
    }
    
}

#Preview {
    CreateStoryView()
}

