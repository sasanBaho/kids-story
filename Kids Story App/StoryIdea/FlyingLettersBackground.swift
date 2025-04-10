//
//  FlyingLettersBackground.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-04-09.
//

import SwiftUI

struct FlyingLettersBackground: View {
    let letters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ")

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<letters.count - 1, id: \.self) { _ in
                    let randomLetter = String(letters.randomElement() ?? "A")
                    let startX = CGFloat.random(in: -20...geo.size.width)
                    let size = CGFloat.random(in: 20...100)
                    let duration = Double.random(in: 10...15)
                    let delay = Double.random(in: 0...1)
                    let startY = CGFloat.random(in: -30...geo.size.height)

                    FlyingLetter(
                        letter: randomLetter,
                        startX: startX,
                        startY: startY,
                        size: size,
                        duration: duration,
                        delay: delay,
                        containerHeight: geo.size.height
                    )
                }
            }
        }
        .ignoresSafeArea()
    }
}

struct FlyingLetter: View {
    let letter: String
    let startX: CGFloat
    let startY: CGFloat
    let size: CGFloat
    let duration: Double
    let delay: Double
    let containerHeight: CGFloat

    @State private var yOffset: CGFloat = 0

    var body: some View {
        Text(letter)
            .font(.system(size: size, weight: .bold))
            .foregroundColor(.gray.opacity(0.07))
            .position(x: startX, y: yOffset)
            .onAppear {
                yOffset = startY // Set initial position instantly
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(
                        Animation.linear(duration: duration)
                            .delay(delay)
                            .repeatForever(autoreverses: false)
                    ) {
                        yOffset = -100 // Float upward out of screen
                    }
                }
            }
    }
}
