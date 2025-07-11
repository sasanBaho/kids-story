//
//  AuthenticationViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-03-14.
//

import Foundation
import FirebaseAuth

@MainActor
final class AuthenticationViewModel: ObservableObject {
    
    init() {
        Task {
            try await signInAnonymous()
        }
    }
    
    func signInAnonymous() async throws {
        let authDataResult = try await AuthenticationManager.shared.signInAnonymous()
        try await UserManager.shared.createNewUser(auth: authDataResult)
    }
}
