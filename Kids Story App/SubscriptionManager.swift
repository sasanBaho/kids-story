//
//  SubscriptionManager.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-06-30.
//

import Foundation
import RevenueCat

/// Manages your RevenueCat configuration and exposes a bindable `isPremium` flag.
class SubscriptionManager: NSObject, ObservableObject, PurchasesDelegate {
    @Published var isSubscribed = false
    @Published var didShowPaywallThisSession = false
    
    override init() {
        super.init()
        
        // 1) Configure RevenueCat
        guard let apiKey = Bundle.main.object(
            forInfoDictionaryKey: "RevenuecatAIApiKey"
        ) as? String else {
            fatalError("Missing RevenuecatAIApiKey in Info.plist")
        }
        Purchases.logLevel = .debug
        Purchases.configure(withAPIKey: apiKey)
        
        // 2) Listen for entitlement updates
        Purchases.shared.delegate = self
    }
    
    // PurchasesDelegate callback
    func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        let unlocked = customerInfo.entitlements["premium"]?.isActive == true
        DispatchQueue.main.async {
            self.isSubscribed = unlocked
        }
    }
}

