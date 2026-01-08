//
//  Message.swift
//  AITutor
//
//  Created by susmita on 19/09/25.
//

import Foundation

// MARK: - Models
struct Message: Identifiable, Equatable {
    let id = UUID()
    let content: String
    let isUser: Bool
}
