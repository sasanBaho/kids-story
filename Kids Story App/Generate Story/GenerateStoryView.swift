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
                Color(.mainGreen) // Background color
                    .edgesIgnoringSafeArea(.all)
                
                
                ScrollView {
                    VStack {
                        Image("mother-kids")
                            .resizable()
                            .scaledToFit()
                            .cornerRadius(10)
                            .padding(.horizontal, 20)
                            .frame(maxWidth: UIScreen.main.bounds.size.width * 1.7)
                            .rotationEffect(Angle.degrees(-9))
                            .offset(y: -60)
                    }
                    .ignoresSafeArea()
                    
                    VStack(alignment: .center) {
//                        Text("Create Story")
//                            .font(.custom("Marker Felt", size: 32))
//                            .foregroundColor(.white)
//
                        
                        VStack(alignment: .leading) {
                            HStack {
                                Text("Your Kid's Name:")
                                    .font(.custom("Arial Rounded MT Bold", size: 18))
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                TextField("Enter your child's name(s)", text: $storyGenerator.kidsName)
                                    .font(.custom("Arial Rounded MT Bold", size: 13))
                                    .frame(height: 40)
                                    .padding(.horizontal, 5)
                                    .foregroundStyle(Color.mainDarkGreen)
                                    .background(Color.white.opacity(0))
                                    .cornerRadius(8)
                                    .disabled(!storyGenerator.useKidsName)
                                    .overlay(
                                         Rectangle()
                                             .frame(height: 1) // Border height
                                             .foregroundColor(.white) // Border color
                                             .padding(.top, 38), // Position at the bottom
                                         alignment: .bottom
                                     )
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
                                    .foregroundColor(.white)
                                    .frame(minWidth:115, alignment: .leading)

                                Spacer()
                                
                                ForEach(AgeRange.allCases, id: \.self) { age in
                                    let isSelected = storyGenerator.kidsAge == age
                                    
                                    Text(age.rawValue)
                                        .font(.custom("Arial Rounded MT Bold", size: 16))
                                        .padding(6)
                                        .frame(maxWidth: .infinity)
                                        .background(isSelected ? Color.white.opacity(1) : Color.white.opacity(0.6))
                                        .foregroundStyle(isSelected ? Color.mainDarkGreen : Color.mainDarkGreen.opacity(0.4))
                                        .cornerRadius(8)
                                        
                                        .onTapGesture {
                                            storyGenerator.kidsAge = age
                                        }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom)
                            
                            ZStack(alignment: .topLeading) {
                                TextEditor(text: $storyGenerator.storyDescription)
                                    .foregroundStyle(Color.mainDarkGreen)
                                    .font(.custom("Arial Rounded MT Bold", size: 16))
                                    .frame(height: 80)
                                    .cornerRadius(7)
                                    .padding(.horizontal, 20)
                                    .tint(.mainDarkGreen)
                                    .autocorrectionDisabled(true)
                                if storyGenerator.storyDescription.isEmpty {
                                    Text("Tell us an idea for the story! \n(e.g., A brave girl exploring a magical forest)")
                                        .font(.custom("Arial Rounded MT Bold", size: 14))
                                        .foregroundColor(.mainDarkGreen.opacity(0.3))
                                        .padding(.top, 5)
                                        .padding(.leading, 30)
                                }
                            }

                            HStack {
                                Text("Story time:")
                                    .font(.custom("Arial Rounded MT Bold", size: 16))
                                    .foregroundColor(.white)
                                    .frame(minWidth:115, alignment: .leading)
                                
                                Spacer()
                                
                                ForEach(StoryTime.allCases, id: \.self) { time in
                                    let isSelected = storyGenerator.storyTime == time
                                    
                                    Text(time.rawValue)
                                        .font(.custom("Arial Rounded MT Bold", size: 16))
                                        .padding(6)
                                        .frame(maxWidth: .infinity)
                                        .background(isSelected ? Color.white.opacity(1) : Color.white.opacity(0.6))
                                        .foregroundStyle(isSelected ? Color.mainDarkGreen : Color.mainDarkGreen.opacity(0.4))
                                        .cornerRadius(8)
                                        .onTapGesture {
                                            storyGenerator.storyTime = time
                                        }
                                }
                            }
                            .padding(.top, 10)
                            .padding(.horizontal, 20)
                            
                            HStack {
                                Text("Story language:")
                                    .font(.custom("Arial Rounded MT Bold", size: 16))
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Menu {
                                    ForEach(Language.allCases, id: \.self) { language in
                                        Button(action: {
                                            storyGenerator.language = language
                                        }) {
                                            Text(language.displayName)
                                                .font(.custom("Arial Rounded MT Bold", size: 16))
                                                .foregroundColor(.mainDarkGreen)
                                        }
                                    }
                                } label: {
                                    HStack {
                                        Text(storyGenerator.language.displayName)
                                            .font(.custom("Arial Rounded MT Bold", size: 16))
                                            .foregroundColor(Color.mainDarkGreen)
                                        Image(systemName: "chevron.down")
                                            .foregroundColor(Color.mainDarkGreen)
                                    }
                                    .cornerRadius(8)
                                }

                            }
                            .padding(.vertical, 15)
                            .padding(.horizontal, 20)
                            
                            RoundedButton(
                                title: "Create My Story!",
                                icon: "book.pages.fill",
                                backgroundColor: .mainDarkGreen,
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
                        }
                        .padding(.bottom, 20)
                        .padding(.top, 20)
                    }
                    .offset(y: -45)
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

