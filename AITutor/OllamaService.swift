//
//  OllamaService.swift
//  AITutor
//
//  Created by susmita on 02/01/26.
//
import Foundation

final class OllamaService {

    private let endpoint = "http://127.0.0.1:11434/api/generate"

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 180   // 3 minutes
        config.timeoutIntervalForResource = 300  // 5 minutes
        return URLSession(configuration: config)
    }()

    func send(prompt: String) async -> String {
        guard let url = URL(string: endpoint) else {
            return "Invalid server URL"
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
                "model": "phi3:latest",
                "prompt": prompt,
                "stream": false,
                "keep_alive": "10m"
            ]

        do {
              request.httpBody = try JSONSerialization.data(withJSONObject: body)
              let (data, _) = try await session.data(for: request)
            if let raw = String(data: data, encoding: .utf8) {
                print("Raw JSON:", raw)
            }
              let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]

              let doneReason = json?["done_reason"] as? String
              let responseText = json?["response"] as? String ?? ""

              if doneReason == "load" {
                  // retry once after load
                  return await send(prompt: prompt)
              }

              return responseText.isEmpty ? "No response" : responseText
          } catch {
              return error.localizedDescription
          }
    }
}

