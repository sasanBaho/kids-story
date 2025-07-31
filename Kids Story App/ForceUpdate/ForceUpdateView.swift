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
            Text(NSLocalizedString("s_better_version", comment: ""))
                .font(.title.bold())
            Text(NSLocalizedString("ve_fixed_some", comment: ""))
                .multilineTextAlignment(.center)
            
            RoundedButton(title: NSLocalizedString("get_new_version", comment: ""), backgroundColor: .mainOrange, textColor: .mainWhite) {
                UIApplication.shared.open(appStoreURL)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .ignoresSafeArea()
    }
}
