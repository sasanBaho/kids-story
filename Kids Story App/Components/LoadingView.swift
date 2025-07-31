//
//  BookLoadingView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-06.
//

import SwiftUI

struct LoadingView: View {
    @State private var flip = false

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Blobs(imageName: "")
                  .frame(width: 310, height: 310)
                  .rotation3DEffect(
                    .degrees(flip ?   0 : -180),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 1
                  )
                  .animation(
                    .linear(duration: 2.4)
                     .repeatForever(autoreverses: true),
                    value: flip
                  )

                Image("boy-reading-book")
                  .resizable()
                  .scaledToFit()
                  .frame(width: 140, height: 140)
            }
            .padding(.top, 40)
            .onAppear { flip.toggle() }

            Text(NSLocalizedString("creating", comment: ""))
              .font(.ArialRoundedBold(size: 14))
              .foregroundStyle(.mainDarkGrey.opacity(0.5))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.mainWhite.opacity(0.8))
        .edgesIgnoringSafeArea(.all)
    }
}
