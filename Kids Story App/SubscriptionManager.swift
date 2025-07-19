//
//  SubscriptionManager.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-06-30.
//

import Foundation
import RevenueCat

/// Central manager for handling subscription status via RevenueCat.
class SubscriptionManager: NSObject, ObservableObject {
    @Published var isSubscribed: Bool = false
    @Published var didShowPaywallThisSession: Bool = false
    @Published var subscriptionStatusIsReady = false
    private var apiKey: String?

    override init() {
        super.init()
        configureRevenueCat()
        fetchCustomerInfo()
    }

    /// Initializes RevenueCat with API key and sets delegate
    private func configureRevenueCat() {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "RevenuecatAIApiKey") as? String else {
            fatalError("Missing RevenuecatAIApiKey in Info.plist")
        }
        apiKey = key
        Purchases.logLevel = .debug
        Purchases.configure(withAPIKey: key)
        Purchases.shared.delegate = self
    }

    /// Fetches latest customer info and updates `isSubscribed`
    private func fetchCustomerInfo() {
        Purchases.shared.getCustomerInfo { [weak self] info, error in
            guard let self = self, let info = info else {
                print("Error fetching customer info:", error?.localizedDescription ?? "Unknown error")
                return
            }
            self.updateSubscriptionStatus(from: info)
        }
    }

    /// Extracts premium entitlement status
    private func updateSubscriptionStatus(from info: CustomerInfo) {
        let hasPremium = info.entitlements["premium"]?.isActive ?? false
        DispatchQueue.main.async {
            self.isSubscribed = hasPremium
            self.subscriptionStatusIsReady = true
        }
    }
}

extension SubscriptionManager: PurchasesDelegate {
    func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        updateSubscriptionStatus(from: customerInfo)
    }
}
