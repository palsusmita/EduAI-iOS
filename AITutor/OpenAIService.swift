//
//  OpenAIService.swift
//  AITutor
//
//  Created by susmita on 19/09/25.
//

import Foundation

struct OpenAIService {
    private let apiKey: String
    
    init() {
        self.apiKey = ""
       // self.apiKey = Bundle.main.openAIKey
    }
    
    func sendMessage(prompt: String) async throws -> String {
        guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else {
            throw URLError(.badURL)
        }
        
        let parameters: [String: Any] = [
            "model": "gpt-4o-mini",
            "messages": [["role": "user", "content": prompt]]
        ]
        
        let jsonData = try JSONSerialization.data(withJSONObject: parameters)
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw NSError(domain: "", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorMessage])
        }
        
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        
        if let choices = json?["choices"] as? [[String: Any]],
           let message = choices.first?["message"] as? [String: Any],
           let content = message["content"] as? String {
            return content
        } else {
            print("DEBUG: API response - \(String(data: data, encoding: .utf8) ?? "")")
            return "⚠️ No response from AI"
        }
    }

    func generatePracticeQuestions(for subject: String) async throws -> [Question] {
        let url = URL(string: "https://api.openai.com/v1/chat/completions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": "gpt-4o-mini",
            "messages": [
                ["role": "system", "content": """
                You are a strict quiz generator.
                Always respond ONLY with valid JSON array.
                Do not include explanations, comments, or markdown.
                """],
                ["role": "user", "content": """
                Generate 5 unique multiple-choice questions for subject \(subject).
                Format strictly like this:

                [
                  {
                    "question": "What is 2+2?",
                    "options": ["2","3","4","5"],
                    "answer": "4"
                  }
                ]
                """]
            ],
            "max_tokens": 500
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(OpenAIResponse.self, from: data)

        guard let content = response.choices.first?.message.content else {
            throw URLError(.badServerResponse)
        }

        // 🟢 Extract JSON part safely
        guard let jsonString = extractJSON(from: content) else {
            throw NSError(domain: "AIError", code: -1,
                          userInfo: [NSLocalizedDescriptionKey: "Response not in JSON format: \(content)"])
        }

        // Debug print to inspect what AI sends back
        print("📝 Raw AI JSON:", jsonString)

        let jsonData = Data(jsonString.utf8)

        do {
            return try JSONDecoder().decode([Question].self, from: jsonData)
        } catch {
            print("❌ Decode error:", error)
            print("⚠️ Failed JSON:", jsonString)
            throw error
        }
    }


    func extractJSON(from text: String) -> String? {
        if let start = text.firstIndex(of: "["),
           let end = text.lastIndex(of: "]") {
            let jsonSubstring = text[start...end]
            return String(jsonSubstring)
        }
        return nil
    }

 }


