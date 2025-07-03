//
//  RewardedViewModel.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-02.
//

import GoogleMobileAds

class RewardedViewModel: NSObject, ObservableObject, FullScreenContentDelegate {
    @Published var watchedAdd = false
    private var rewardedAd: RewardedAd?
    
    var onAdDismissed: (() -> Void)?
    
    
    func loadAd() async {
        do {
            rewardedAd = try await RewardedAd.load(
                with: "ca-app-pub-3940256099942544/1712485313", request: Request())
            // [START set_the_delegate]
            rewardedAd?.fullScreenContentDelegate = self
            // [END set_the_delegate]
        } catch {
            print("Failed to load rewarded ad with error: \(error.localizedDescription)")
        }
    }
    // [END load_ad]
    
    // [START show_ad]
    func showAd(onDismiss: @escaping () -> Void) {
        guard let rewardedAd = rewardedAd else {
            return print("Ad wasn't ready.")
        }
        
        rewardedAd.present(from: nil) {
            _ = rewardedAd.adReward
            //self.watchedAdd = true
            
            // ① call your playback
            self.onAdDismissed = onDismiss
            
            // ② preload the next ad
            Task { await self.loadAd() }
        }
    }
    // [END show_ad]
    
    // MARK: - GADFullScreenContentDelegate methods
    
    // [START ad_events]
    func adDidRecordImpression(_ ad: FullScreenPresentingAd) {
        print("\(#function) called")
    }
    
    func adDidRecordClick(_ ad: FullScreenPresentingAd) {
        print("\(#function) called")
    }
    
    func ad(
        _ ad: FullScreenPresentingAd,
        didFailToPresentFullScreenContentWithError error: Error
    ) {
        print("\(#function) called")
    }
    
    func adWillPresentFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("\(#function) called")
    }
    
    func adWillDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("\(#function) called")
    }
    
    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        // Clear the loaded ad
        rewardedAd = nil
        
        // Fire the dismissal callback
        DispatchQueue.main.async {
            self.onAdDismissed?()
            self.onAdDismissed = nil
        }
        
        // And load the next one
        Task { await loadAd() }
    }
    // [END ad_events]
}
