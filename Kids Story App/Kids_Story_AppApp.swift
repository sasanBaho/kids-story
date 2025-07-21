//
//  Kids_Story_AppApp.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-02-26.
//

import SwiftUI
import FirebaseCore
import RevenueCat
import RevenueCatUI
import FirebaseRemoteConfig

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
    
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding: Bool = false
    
    @StateObject private var subscriptionManager = SubscriptionManager()
    @StateObject private var authViewModel = AuthenticationViewModel()
    @StateObject private var updater = VersionUpdater()
    @StateObject private var audioCreditsModel = AudioCreditsModel()
    
    @State private var shouldShowPaywall = false
    
    private let apiKey: String = {
        if let envKey = ProcessInfo.processInfo.environment["RevenuecatAIApiKey"] {
            return envKey
        }

        guard let plistKey = Bundle.main.object(forInfoDictionaryKey: "RevenuecatAIApiKey") as? String,
              !plistKey.isEmpty else {
            fatalError("❌ RevenuecatAIApiKey not found in Info.plist or environment")
        }

        return plistKey
    }()

    
    init() {
        Purchases.configure(withAPIKey: apiKey)
        
        UserDefaults.standard.register(defaults: [
          "useKidsName": true
        ])
    }

    var body: some Scene {
        WindowGroup {
            if updater.needsForceUpdate {
                ForceUpdateView()
            } else {
                if hasSeenOnboarding {
                    TabViewBuilder()
                        .environmentObject(subscriptionManager)
                        .environmentObject(audioCreditsModel)
                        .task {
                                do {
                                    let user = try AuthenticationManager.shared.getAuthenticatedUser()
                                    await audioCreditsModel.loadCredits(for: user.uid)
                                } catch {
                                    print("User not authenticated: \(error.localizedDescription)")
                                }
                            }
                } else {
                    OnboardingView()
                }
            }
        }
    }
}
