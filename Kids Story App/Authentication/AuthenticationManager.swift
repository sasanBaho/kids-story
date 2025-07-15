//
//  Untitled.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-14.
//
import Foundation
import FirebaseAuth

struct AuthDataResultModel {
    let uid: String
    
    init(user: User) {
        self.uid = user.uid
    }
}


final class AuthenticationManager {
    
    static var shared = AuthenticationManager()
    
    private init() {}
    
    func getAuthenticatedUser() throws -> AuthDataResultModel {
        guard let user =  Auth.auth().currentUser else {
            throw URLError(.badServerResponse)
        }
        
        return AuthDataResultModel(user: user)
    }
    
    //@discardableResult
    func signInAnonymous() async throws -> AuthDataResultModel {
        let authDataResult = try await Auth.auth().signInAnonymously()
        return AuthDataResultModel(user: authDataResult.user)
    }
}
