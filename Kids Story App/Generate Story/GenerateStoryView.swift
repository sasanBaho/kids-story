//
//  GenerateStoryView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-09.
//
import SwiftUI

struct GenerateStoryView: View {
    @StateObject var viewModel = GenerateStoryViewModel()
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var showStoryView = false
    
    @StateObject private var storyGenerator = StoryGenerator()
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(gradient: Gradient(colors: [.mainLightBlue, .white, .mainLightPurple,.mainLightBlue, .mainLightBlue, .white, .mainLightBlue]), startPoint: .topLeading , endPoint: .bottomTrailing)
                    .edgesIgnoringSafeArea(.all)
                
                ScrollView {
                    VStack(alignment: .center) {
                        HStack () {
                            Spacer()
                            
                            Image("girl-reading")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 170)
                                .padding(.trailing, 30)
                                
                        }
                        VStack(alignment: .leading) {
                            HStack {
                                Text("Your Kid's Name:")
                                    .font(.custom("Arial Rounded MT Bold", size: 17))
                                    .foregroundColor(.mainDarkBlue)
                                
                                Spacer()
                                
                                TextField("Enter your child's name(s)", text: $storyGenerator.kidsName)
                                    .font(.custom("Arial Rounded MT Bold", size: 14))
                                    .frame(height: 40)
                                    .padding(.horizontal, 5)
                                    .foregroundStyle(Color.black.opacity(0.8))
                                    .background(Color.white.opacity(0))
                                    .cornerRadius(8)
                                    .disabled(!storyGenerator.useKidsName)
                                    .overlay(
                                        Rectangle()
                                            .frame(height: 1)
                                            .foregroundColor(Color.mainDarkBlue)
                                            .padding(.top, 38),
                                        alignment: .bottom
                                    )
                                    .opacity(storyGenerator.useKidsName ? 1 : 0.3)
                            }
                            .padding(.horizontal)
                            
                            Toggle(isOn: $storyGenerator.useKidsName) {
                            }
                            .toggleStyle(CustomToggleStyle(isOn: $storyGenerator.useKidsName))
                            .padding(.horizontal)
                            .padding(.vertical, 10)
                            
                            HStack {
                                Text("Your kid’s age:")
                                    .font(.custom("Arial Rounded MT Bold", size: 16))
                                    .foregroundColor(.mainDarkBlue)
                                    .frame(minWidth:115, alignment: .leading)
                                
                                Spacer()
                                
                                ForEach(AgeRange.allCases, id: \.self) { age in
                                    let isSelected = storyGenerator.kidsAge == age
                                    
                                    Text(age.rawValue)
                                        .font(.custom("Arial Rounded MT Bold", size: 16))
                                        .padding(6)
                                        .frame(maxWidth: .infinity)
                                        .background(isSelected ? Color.white.opacity(1) : Color.white.opacity(0.6))
                                        .foregroundStyle(isSelected ? Color.mainDarkBlue : Color.mainDarkBlue.opacity(0.8))
                                        .cornerRadius(8)
                                    
                                        .onTapGesture {
                                            storyGenerator.kidsAge = age
                                        }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom)
                            
                            Text("Tell us an idea for the story!")
                                .font(.custom("Arial Rounded MT Bold", size: 16))
                                .foregroundColor(.mainDarkBlue)
                                .padding(.horizontal)
                            
                            ZStack(alignment: .topLeading) {
                                TextEditor(text: $storyGenerator.storyDescription)
                                    .foregroundStyle(Color.black.opacity(0.8))
                                    .font(.custom("Arial Rounded MT Bold", size: 16))
                                    .frame(height: 80)
                                    .cornerRadius(7)
                                    .padding(.horizontal)
                                    .tint(Color.black.opacity(0.7))
                                    .autocorrectionDisabled(true)
                                if storyGenerator.storyDescription.isEmpty {
                                    Text("e.g., A brave girl exploring a magical forest")
                                        .font(.custom("Arial Rounded MT Bold", size: 14))
                                        .foregroundColor(.gray.opacity(0.4))
                                        .padding(.top, 5)
                                        .padding(.leading, 22)
                                }
                            }
                            
                            HStack {
                                Text("Story time:")
                                    .font(.custom("Arial Rounded MT Bold", size: 16))
                                    .foregroundColor(.mainDarkBlue)
                                    .frame(minWidth:115, alignment: .leading)
                                
                                Spacer()
                                
                                ForEach(StoryTime.allCases, id: \.self) { time in
                                    let isSelected = storyGenerator.storyTime == time
                                    
                                    Text(time.rawValue)
                                        .font(.custom("Arial Rounded MT Bold", size: 16))
                                        .padding(6)
                                        .frame(maxWidth: .infinity)
                                        .background(isSelected ? Color.white.opacity(1) : Color.white.opacity(0.6))
                                        .foregroundStyle(isSelected ? Color.mainDarkBlue : Color.mainDarkBlue.opacity(0.8))
                                        .cornerRadius(8)
                                        .onTapGesture {
                                            storyGenerator.storyTime = time
                                        }
                                }
                            }
                            .padding(.top, 10)
                            .padding(.horizontal)
                            
                            HStack {
                                Text("Story language:")
                                    .font(.custom("Arial Rounded MT Bold", size: 16))
                                    .foregroundColor(.mainDarkBlue)
                                
                                Spacer()
                                
                                Menu {
                                    ForEach(Language.allCases, id: \.self) { language in
                                        Button(action: {
                                            storyGenerator.language = language
                                        }) {
                                            Text(language.displayName)
                                                .font(.custom("Arial Rounded MT Bold", size: 16))
                                                .foregroundColor(.mainDarkBlue)
                                        }
                                    }
                                } label: {
                                    HStack {
                                        Text(storyGenerator.language.displayName)
                                            .font(.custom("Arial Rounded MT Bold", size: 16))
                                            .foregroundColor(Color.mainDarkBlue)
                                        Image(systemName: "chevron.down")
                                            .foregroundColor(Color.mainDarkBlue)
                                    }
                                    .cornerRadius(8)
                                }
                                
                            }
                            .padding(.vertical, 15)
                            .padding(.horizontal)
                            
                            RoundedButton(
                                title: "Create My Story!",
                                icon: "book.pages.fill",
                                backgroundColor: .mainDarkBlue,
                                shadowColor: .white,
                                textColor: .white
                            ) {
                                withAnimation {
                                    viewModel.sendMessage(userMessage: storyGenerator.prompt)
                                    showStoryView = true
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top)
                            .zIndex(100)
                            
                            HStack () {
                                Image("boy-reading")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 180)
                                    .rotationEffect(Angle(degrees: -7))
                                    .padding(.leading, 40)
                                
                                Spacer()
                            }
                            .offset(x: 00, y: -10)
                        }
                        .padding(.bottom, 20)
                    }
                    .padding(.horizontal, 20)
                }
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
        }.onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}

#Preview {
    GenerateStoryView()
}

