//
//  FreeAudioCounter.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-16.
//

import SwiftUI

struct FreeAudioCounter: View {
    @EnvironmentObject var audioCredits: AudioCreditsModel
    var isSubscribed: Bool
    @Binding var showPaywall: Bool
    
    var body: some View {
        VStack {
            if !isSubscribed {
                Text(String.localizedStringWithFormat(
                    NSLocalizedString("free_plays_left", comment: ""),
                    audioCredits.freeAudioPlayCount
                  ))
                    .font(.caption)
                    .foregroundColor(.mainDarkGrey)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 5)
                    .background(audioCredits.freeAudioPlayCount == 0 ? .red.opacity(0.5) : Color.mainYellow.opacity(0.5))
                    .cornerRadius(8)
                
                if audioCredits.freeAudioPlayCount == 0 {
                    Text(NSLocalizedString("subscibe_unlimited_plays", comment: ""))
                        .padding(.top, 3)
                        .font(.ArialRoundedBold(size: 12))
                        .foregroundStyle(.mainBlue)
                        .underline(true)
                        .onTapGesture {
                            showPaywall = true
                        }
                }
            }
        }
    }
}
