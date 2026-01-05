//
//  OpenAIResponse.swift
//  AITutor
//
//  Created by susmita on 20/09/25.
//

import Foundation

struct OpenAIResponse: Codable {
    struct Choice: Codable {
        struct Message: Codable {
            let role: String
            let content: String
        }
        let message: Message
    }
    let choices: [Choice]
}
