//
//  VersionUpdater.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-05.
//

import Foundation
import FirebaseRemoteConfig
import Combine

final class VersionUpdater: ObservableObject {
  @Published private(set) var needsForceUpdate = false

  private let remoteConfig: RemoteConfig
  private var cancellables = Set<AnyCancellable>()

  init() {
    remoteConfig = RemoteConfig.remoteConfig()
    // OPTIONAL: set a minimum fetch interval for dev
    let settings = RemoteConfigSettings()
    settings.minimumFetchInterval = 0 // for testing; bump to e.g. 3600 in prod
    remoteConfig.configSettings = settings

    // Set default values (bundled in the app)
    remoteConfig.setDefaults([
      "min_required_version": Bundle.main.object(
        forInfoDictionaryKey: "CFBundleShortVersionString"
      ) as? NSObject ?? "1.0.0" as NSObject
    ])

    // Fetch and activate
    fetchAndActivate()
  }

  private func fetchAndActivate() {
    remoteConfig.fetchAndActivate { [weak self] status, error in
      guard let self = self else { return }
      if let error = error {
        print("RemoteConfig fetch error:", error)
        return
      }
      self.checkVersion()
    }
  }

  private func checkVersion() {
    // 1️⃣ Read the configured minimum version
    let minVersion = remoteConfig["min_required_version"].stringValue ?? "0.0.0"
    // 2️⃣ Get the current app version
    let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.0.0"
    // 3️⃣ Compare semantically
    if VersionUpdater.isVersion(currentVersion, lessThan: minVersion) {
      DispatchQueue.main.async {
        self.needsForceUpdate = true
      }
    }
  }

  // Simple semver compare (works for numeric components)
  private static func isVersion(_ a: String, lessThan b: String) -> Bool {
    let aParts = a.split(separator: ".").compactMap { Int($0) }
    let bParts = b.split(separator: ".").compactMap { Int($0) }
    for i in 0..<max(aParts.count, bParts.count) {
      let av = i < aParts.count ? aParts[i] : 0
      let bv = i < bParts.count ? bParts[i] : 0
      if av < bv { return true }
      if av > bv { return false }
    }
    return false
  }
}
