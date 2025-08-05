//
//  UserManager.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-14.
//

import Foundation
import FirebaseFirestore

final class UserManager {
    
    static let shared = UserManager()
    private init() { }
    
    private let db = Firestore.firestore()
    
    // MARK: - Create New User
    func createNewUser(auth: AuthDataResultModel) async throws {
        let userDocRef = db.collection("users").document(auth.uid)
            
            let userDoc = try await userDocRef.getDocument()
            
            if userDoc.exists {
                print("User already exists, not overwriting data.")
                return
            }
            
            let userData: [String: Any] = [
                "user_Id": auth.uid,
                "date_created": Timestamp(),
                "storiesId": [],
                "audioPlayedCount": 0,
                "storyGeneratedCount": 0,
                "isSubscribed": false
            ]
            
            try await userDocRef.setData(userData, merge: true)
    }

}

