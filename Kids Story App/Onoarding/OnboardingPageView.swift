//
//  OnboardingPageView.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-04.
//

import SwiftUI

// MARK: - Data Model
struct OnboardingPage: Identifiable {
    let id: Int
    let imageName: String
    let title: String
    let subtitle: String
}

// MARK: - Single Page View
struct OnboardingPageView: View {
    let page: OnboardingPage
    
    @State var minGrowth = 6
    var minGrowthProxy: Binding<Double>{
        Binding<Double>(get: {
            return Double(minGrowth)
        }, set: {
            minGrowth = Int($0.rounded())
        })
    }
    
    @State var edges = 8
    var edgesProxy: Binding<Double>{
        Binding<Double>(get: {
            return Double(edges)
        }, set: {
            edges = Int($0.rounded())
        })
    }
    
    @State var blobVector1 = AnimatableCGPointVector.zero
    @State var blobVector2 = AnimatableCGPointVector.zero
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
         
            Text(page.title)
                .font(.ArialRoundedBold(size: 28))
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .padding()
            
            // Shapes
            ZStack {
                let shape1 = BlobShape(controlPoints: blobVector1)
                let shape2 = BlobShape(controlPoints: blobVector2)
                
                shape1
                    .fill(Color.yellow.opacity(0.5))
                    .overlay( // overlay the shape with the same shape to create outline
                        shape1
                            .stroke(Color.yellow, lineWidth: 0)
                    )
                shape2
                    .fill(Color.orange.opacity(0.5))
                    .overlay( // overlay the shape with the same shape to create outline
                        shape2
                            .stroke(Color.orange, lineWidth: 0)
                    )
                
                Image(page.imageName)
                    .resizable()
                    .frame(width: 190, height: 190)
            }
            .aspectRatio(1, contentMode: .fit)
            
            Text(page.subtitle)
                .font(.ArialRoundedBold(size: 15))
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            
            Spacer()
        }
        .onAppear {
            blobVector1 = BlobShape.createPoints(minGrowth: minGrowth, edges: edges)
            blobVector2 = BlobShape.createPoints(minGrowth: minGrowth, edges: edges)
            
        }
    }
}

#Preview {
    OnboardingView()
}
