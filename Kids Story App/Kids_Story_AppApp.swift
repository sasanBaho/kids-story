//
//  Kids_Story_AppApp.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-02-26.
//

import SwiftUI
import FirebaseCore
import RevenueCat

class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()

    return true
  }
}

@main
struct Kids_Story_AppApp: App {
    // register app delegate for Firebase setup
     @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    init() {
        Purchases.configure(withAPIKey: "your_revenuecat_public_sdk_key")
    }

    var body: some Scene {
        WindowGroup {
            TabViewBuilder()
        }
    }
}
