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
    @FocusState private var isTextEditorFocused: Bool
    
    @StateObject private var storyGenerator = StoryGenerator()
    
    var body: some View {
        VStack {
            VStack {
                
            }
            .padding()
            
            ScrollView { // The ScrollView will now hold all the content
                VStack(alignment: .leading, spacing: 20) { // Add spacing for the content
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
                                    .foregroundColor(Color.black)
                                    .padding(.top, 38),
                                alignment: .bottom
                            )
                            .opacity(storyGenerator.useKidsName ? 1 : 0.3)
                    }
                    .padding(.horizontal)
                    
                    Toggle(isOn: $storyGenerator.useKidsName) {
                    }
                    .toggleStyle(CustomToggleStyle(isOn: $storyGenerator.useKidsName, text: Text("Make my child the hero of the story!")))
                    .padding(.horizontal)
                    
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
                                .background(isSelected ? Color.mainOrange : Color.mainOrange.opacity(0.3))
                                .foregroundStyle(isSelected ? Color.black.opacity(0.8) : Color.black.opacity(0.8))
                                .cornerRadius(8)
                            
                                .onTapGesture {
                                    storyGenerator.kidsAge = age
                                }
                        }
                    }
                    .padding(.horizontal)
                    
                    Text("Tell us an idea for the story!")
                        .font(.custom("Arial Rounded MT Bold", size: 16))
                        .foregroundColor(.mainDarkBlue)
                        .padding(.horizontal)
                    
                    ZStack(alignment: .topLeading) {
                        TextEditor(text: $storyGenerator.storyDescription)
                            .foregroundStyle(Color.black.opacity(0.8))
                            .font(.custom("Arial Rounded MT Bold", size: 16))
                            .frame(height: 100)
                            .cornerRadius(7)
                            .padding(.horizontal)
                            .tint(Color.black.opacity(0.7))
                            .autocorrectionDisabled(true)
                            .focused($isTextEditorFocused)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.black, lineWidth: 1)
                            )
                            .cornerRadius(10)
                        if storyGenerator.storyDescription.isEmpty {
                            Text("e.g., A brave girl exploring a magical forest")
                                .font(.custom("Arial Rounded MT Bold", size: 14))
                                .foregroundColor(.gray.opacity(0.4))
                                .padding(.top, 5)
                                .padding(.leading, 22)
                                .onTapGesture {
                                    isTextEditorFocused = true
                                }
                        }
                    }
                    .padding(.bottom)
                    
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
                                .background(isSelected ? Color.mainOrange : Color.mainOrange.opacity(0.3))
                                .foregroundStyle(isSelected ? Color.black.opacity(0.8) : Color.black.opacity(0.8))
                                .cornerRadius(8)
                                .onTapGesture {
                                    storyGenerator.storyTime = time
                                }
                        }
                    }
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
                                }
                            }
                        } label: {
                            HStack {
                                Text(storyGenerator.language.displayName)
                                    .font(.custom("Arial Rounded MT Bold", size: 16))
                                    .foregroundColor(Color.black.opacity(0.8))
                                Image(systemName: "chevron.down")
                                    .foregroundColor(Color.black.opacity(0.8))
                                    .font(.custom("Arial Rounded MT Bold", size: 20))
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
                        shadowColor: .mainOrange,
                        textColor: .white
                    ) {
                        viewModel.sendMessage(userMessage: storyGenerator.prompt)
                        showStoryView = true
                    }
                    .padding(.horizontal, 10)
                    .padding(.top)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20) // Add padding to the bottom to prevent content from being cut off
            }
            VStack {
                
            }
        }
        .alert(isPresented: $showErrorAlert) {
            Alert(title: Text("Error"), message: Text(errorMessage), dismissButton: .default(Text("OK")))
        }
        .onReceive(viewModel.errorPublisher) { error in
            errorMessage = error.localizedDescription
            showErrorAlert = true
        }
        .sheet(isPresented: $showStoryView) {
            ReadStoryView(storyText: viewModel.storyText, storyTitle: viewModel.storyTitle)
                .presentationDetents([.fraction(1.0)])
                .presentationDragIndicator(.visible)
        }
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
    
}

#Preview {
    GenerateStoryView()
}
