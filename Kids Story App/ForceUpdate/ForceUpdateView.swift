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
      Text("Update Required")
        .font(.title.bold())
      Text("Please update Kids Story App to continue.")
        .multilineTextAlignment(.center)
    
        RoundedButton(title: "Update Now", backgroundColor: .mainGreen, textColor: .white) {
            UIApplication.shared.open(appStoreURL)
        }
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(.systemBackground))
    .ignoresSafeArea()
  }
}
