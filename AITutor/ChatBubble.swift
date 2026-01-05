//
//  ChatBubble.swift
//  AITutor
//
//  Created by susmita on 19/09/25.
//

import SwiftUI

struct ChatBubble: View {
    let text: String
    let isUser: Bool

    var body: some View {
        HStack {
            if isUser { Spacer() }

            Text(text)
                .padding(12)
                .foregroundColor(isUser ? .white : .primary)
                .background(isUser ? Color.blue : Color(.systemGray5))
                .cornerRadius(16)
                .frame(maxWidth: UIScreen.main.bounds.width * 0.7,
                       alignment: isUser ? .trailing : .leading)

            if !isUser { Spacer() }
        }
        .padding(.horizontal)
    }
}

