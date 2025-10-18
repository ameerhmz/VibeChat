// GroqClient.swift
// Centralized GROQ networking and key handling

import Foundation
import UIKit

enum GroqError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case httpStatus(Int)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "GROQ API key is missing or invalid. Add it in Settings."
        case .invalidResponse:
            return "Invalid response from server."
        case .httpStatus(let code):
            return "API Error (Status \(code))"
        }
    }
}

struct GroqClient {
    func sendChat(model: String, systemMessage: String, userContent: Any) async throws -> Data {
        guard let url = URL(string: "https://api.groq.com/openai/v1/chat/completions") else {
            throw GroqError.invalidResponse
        }

        // Load and validate key
        guard let apiKey = Keychain.loadAPIKey(), apiKey.hasPrefix("gsk_"), apiKey.count >= 20 else {
            throw GroqError.missingAPIKey
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": systemMessage],
                ["role": "user", "content": userContent]
            ],
            "temperature": 0.7,
            "max_tokens": 800
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
            throw GroqError.httpStatus(httpResponse.statusCode)
        }
        return data
    }
}
