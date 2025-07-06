//
//  Blobs.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-04.
//

import SwiftUI

struct Blobs: View {
    @State var blobVector1 = AnimatableCGPointVector.zero
    @State var blobVector2 = AnimatableCGPointVector.zero
    var imageName: String = "girl-reading-book"
    var imageSize: CGFloat = 240
    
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
    
    var body: some View {
        ZStack {
            let shape1 = BlobShape(controlPoints: blobVector1)
            let shape2 = BlobShape(controlPoints: blobVector2)
            
            shape1
                .fill(Color.mainBlue.opacity(0.5))
                .overlay( // overlay the shape with the same shape to create outline
                    shape1
                        .stroke(Color.yellow, lineWidth: 0)
                )
            shape2
                .fill(Color.mainLightGreen.opacity(0.5))
                .overlay( // overlay the shape with the same shape to create outline
                    shape2
                        .stroke(Color.mainBlue, lineWidth: 0)
                )
            
            Image(imageName)
                .resizable()
                .frame(width: imageSize, height: imageSize)
        }
        .onAppear {
            blobVector1 = BlobShape.createPoints(minGrowth: minGrowth, edges: edges)
            blobVector2 = BlobShape.createPoints(minGrowth: minGrowth, edges: edges)
            
        }
        
    }
}
