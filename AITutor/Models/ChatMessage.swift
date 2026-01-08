//
//  ChatMessage.swift
//  AITutor
//
//  Created by susmita on 07/01/26.
//

import Foundation

struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
}

