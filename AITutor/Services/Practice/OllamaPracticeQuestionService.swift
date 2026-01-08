//
//  OllamaPracticeQuestionService.swift
//  AITutor
//
//  Created by susmita on 07/01/26.
//

import Foundation

final class OllamaPracticeQuestionService: PracticeQuestionsService {

    private let endpoint = "http://127.0.0.1:11434/api/generate"

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 180
        config.timeoutIntervalForResource = 300
        return URLSession(configuration: config)
    }()
    
    func generatePracticeQuestions(for subject: String) async throws -> [Question] {

        let prompt = practicePrompt(for: subject)

        guard let url = URL(string: endpoint) else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": "phi3:latest",
            "prompt": prompt,
            "stream": false
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await session.data(for: request)

        let ollamaResponse = try JSONDecoder().decode(
            OllamaGenerateResponse.self,
            from: data
        )

        let rawText = ollamaResponse.response
        print("🧠 Raw text:\n\(rawText)")

        return parseQuestions(from: rawText)
    }

    // MARK: - Prompt
    private func practicePrompt(for subject: String) -> String {
    """
    Generate exactly 5 multiple choice questions for "\(subject)".

    Use EXACT format (do not change):

    Q1: <question text>
    A) <option>
    B) <option>
    C) <option>
    D) <option>
    Answer: A

    Q2: <question text>
    A) <option>
    B) <option>
    C) <option>
    D) <option>
    Answer: B

    Q3: <question text>
    A) <option>
    B) <option>
    C) <option>
    D) <option>
    Answer: C

    Q4: <question text>
    A) <option>
    B) <option>
    C) <option>
    D) <option>
    Answer: D

    Q5: <question text>
    A) <option>
    B) <option>
    C) <option>
    D) <option>
    Answer: A

    Rules:
    - Do NOT add explanations
    - Do NOT add extra text
    - Do NOT add markdown
    """
    }

    private func extractJSONArray(from text: String) -> String? {
        guard
            let start = text.firstIndex(of: "["),
            let end = text.lastIndex(of: "]")
        else {
            return nil
        }
        return String(text[start...end])
    }

}
private func parseQuestions(from text: String) -> [Question] {

    let lines = text
        .components(separatedBy: .newlines)
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty }

    var questions: [Question] = []

    var currentQuestion = ""
    var options: [String] = []
    var answer = ""

    for line in lines {

        if line.starts(with: "Q") {
            if !currentQuestion.isEmpty && options.count == 4 {
                questions.append(
                    Question(
                        question: currentQuestion,
                        options: options,
                        answer: answer
                    )
                )
            }
            currentQuestion = line.replacingOccurrences(of: #"Q\d+:\s*"#,
                                                        with: "",
                                                        options: .regularExpression)
            options = []
            answer = ""

        } else if line.starts(with: "A)") ||
                  line.starts(with: "B)") ||
                  line.starts(with: "C)") ||
                  line.starts(with: "D)") {

            let option = line.dropFirst(2).trimmingCharacters(in: .whitespaces)
            options.append(option)

        } else if line.starts(with: "Answer:") {
            answer = line
                .replacingOccurrences(of: "Answer:", with: "")
                .trimmingCharacters(in: .whitespaces)
                .uppercased()
        }
    }

    // Append last question
    if !currentQuestion.isEmpty && options.count == 4 {
        questions.append(
            Question(
                question: currentQuestion,
                options: options,
                answer: answer
            )
        )
    }

    print("✅ Parsed questions:", questions.count)
    return questions
}

struct QuestionDTO: Decodable {
    let question: String
    let options: [String]
    let answer: String
}
