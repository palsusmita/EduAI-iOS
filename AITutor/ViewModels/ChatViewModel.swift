//
//  ChatViewModel.swift
//  AITutor
//
//  Created by susmita on 07/01/26.
//

import Foundation

// Lightweight protocol to allow swapping the concrete service if needed.
protocol ChatService {
    func send(prompt: String) async -> String
}

final class ChatViewModel: ObservableObject {

    @Published var messages: [ChatMessage] = []
    @Published var inputText: String = ""
    @Published var isLoading: Bool = false

    private let service: ChatService

    init(service: ChatService = OllamaService()) {
        self.service = service
    }

    @MainActor
    func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        messages.append(ChatMessage(text: text, isUser: true))
        inputText = ""
        isLoading = true

        Task {
            let reply = await service.send(prompt: text)
            await MainActor.run {
                self.messages.append(ChatMessage(text: reply, isUser: false))
                self.isLoading = false
            }
        }
    }
}

extension OllamaService: ChatService {}

