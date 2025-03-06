import SwiftUI

struct GenerateStoryView: View {
    @StateObject var viewModel = GenerateStoryViewModel()
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var showStoryView = false
    
    @StateObject private var storyGenerator = StoryGenerator()
    
    var body: some View {
            NavigationStack {
                VStack {
                    VStack {
                        Form {
                            Section(header: Text("Kid's Information").bold().foregroundStyle(Color.purple)) {
                                TextField("Kid's Name", text: $storyGenerator.kidsName).padding(.vertical, 8)

                                Toggle(isOn: $storyGenerator.useKidsName) {
                                    Text("Use my kid's name as a main character")
                                }
                                .padding(.vertical, 8)

                                HStack {
                                    Text("Age:").font(.callout)
                                    Picker("Kid's Age", selection: $storyGenerator.kidsAge) {
                                        ForEach(AgeRange.allCases, id: \.self) { age in
                                            Text(age.rawValue).tag(age)
                                        }
                                    }
                                    .pickerStyle(SegmentedPickerStyle())
                                    .padding(.vertical, 8)
                                }
                            }

                            Section(header: Text("Story Details").bold().foregroundStyle(Color.indigo)) {
                                TextField("Kid's Name",text: $storyGenerator.storyDescription)
                                    .frame(minHeight: 100)

                                HStack {
                                    Text("length:").font(.callout)
                                    Picker("Story Length", selection: $storyGenerator.storyLength) {
                                        Text("3-5").tag("3-5")
                                        Text("5-7").tag("5-7")
                                        Text("7-10").tag("7-10")
                                    }
                                    .pickerStyle(SegmentedPickerStyle())
                                    .padding(.vertical, 8)

                                    Text("minutes").font(.callout)
                                }

                                Picker("Language", selection: $storyGenerator.language) {
                                    ForEach(Language.allCases, id: \.self) { language in
                                        Text(language.displayName).tag(language)
                                    }
                                }
                                .pickerStyle(.menu)
                                .padding(.vertical, 8)

                                Button(action: {
                                    viewModel.sendMessage(userMessage: storyGenerator.prompt) // Use storyGenerator.prompt
                                    showStoryView = true
                                }) {
                                    Text("Generate Story")
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.blue)
                                        .foregroundColor(.white)
                                        .cornerRadius(10)
                                }
                                Text("You have been used 3 out of 5 story generating.")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity)
                            }
                        }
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
            }
        }
    }

    #Preview {
        GenerateStoryView()
    }
