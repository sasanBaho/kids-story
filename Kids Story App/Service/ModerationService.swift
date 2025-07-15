//
//  ModerationService.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-14.
//

import Foundation

struct OpenAIModerationResponse: Decodable {
  struct Result: Decodable {
    let flagged: Bool
  }
  let results: [Result]
}

class ModerationService {
  private let apiKey: String = {
    guard let key = Bundle
            .main
            .object(forInfoDictionaryKey: "OpenAIApiKey") as? String,
          !key.isEmpty
    else {
      fatalError("Missing OpenAIApiKey in Info.plist")
    }
    return key
  }()

  /// Returns true if the text is flagged as inappropriate
  func isInappropriate(text: String) async throws -> Bool {
    guard let url = URL(string: "https://api.openai.com/v1/moderations") else {
      throw URLError(.badURL)
    }

    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")

    let body = ["input": text]
    request.httpBody = try JSONEncoder().encode(body)

    let (data, response) = try await URLSession.shared.data(for: request)
    guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
      let msg = String(data: data, encoding: .utf8) ?? "Unknown moderation error"
      throw NSError(
        domain: "ModerationService",
        code: (response as? HTTPURLResponse)?.statusCode ?? 0,
        userInfo: [NSLocalizedDescriptionKey: msg]
      )
    }

    let result = try JSONDecoder().decode(OpenAIModerationResponse.self, from: data)
    // We only send one input, so check results[0]
    return result.results.first?.flagged ?? false
  }
}
