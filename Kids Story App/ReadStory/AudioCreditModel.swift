//
//  AudioCreditModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-13.
//

import Foundation
import FirebaseFirestore

@MainActor
class AudioCreditsModel: ObservableObject {
    @Published var freeAudioPlayCount: Int = 3
    @Published var isLoading: Bool = true
    
    private let db = Firestore.firestore()
    
    func loadCredits(for userId: String) async {
        isLoading = true
        defer { isLoading = false }
        
        let userRef = db.collection("users").document(userId)
        do {
            let doc = try await userRef.getDocument()
            if let count = doc.data()?["freeAudioPlayCount"] as? Int {
                freeAudioPlayCount = count
            } else {
                // First time user: set initial credits
                try await userRef.setData(["freeAudioPlayCount": 3], merge: true)
                freeAudioPlayCount = 3
            }
        } catch {
            print("Failed to load audio credits: \(error.localizedDescription)")
        }
    }
    
    func decrementCredits(for userId: String) async {
        guard freeAudioPlayCount > 0 else { return }
        freeAudioPlayCount -= 1
        let userRef = db.collection("users").document(userId)
        do {
            try await userRef.updateData(["freeAudioPlayCount": freeAudioPlayCount])
        } catch {
            print("Failed to update credits: \(error.localizedDescription)")
        }
    }
}
