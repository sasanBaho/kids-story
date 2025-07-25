//
//  ForceUpdateView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-05.
//

import SwiftUI

struct ForceUpdateView: View {
  private let appStoreURL = URL(string: "itms-apps://apple.com/app/6747875001")!
  var body: some View {
    VStack(spacing: 24) {
      Image("app-icon")
        .resizable()
        .frame(width: 80, height: 80)
      Text("There's a better version of the app waiting for you!")
        .font(.title.bold())
      Text("We've fixed some bugs and added new features. Update now to enjoy them!")
        .multilineTextAlignment(.center)
    
        RoundedButton(title: "Get new version", backgroundColor: .mainOrange, textColor: .mainWhite) {
            UIApplication.shared.open(appStoreURL)
        }
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(.systemBackground))
    .ignoresSafeArea()
  }
}
