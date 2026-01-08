//
//  ChatView.swift
//  AITutor
//
//  Created by susmita on 19/09/25.
//

import SwiftUI

struct ChatView: View {

    @StateObject private var viewModel = ChatViewModel()

    var body: some View {
        VStack {
            // Chat messages
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(viewModel.messages) { message in
                            ChatBubble(
                                text: message.text,
                                isUser: message.isUser
                            )
                            .id(message.id)
                        }

                        // AI typing indicator
                        if viewModel.isLoading {
                            HStack {
                                ProgressView()
                                Text("AI is thinking…")
                                    .foregroundColor(.gray)
                                Spacer()
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.top)
                }
                .background(Color(.systemGroupedBackground))
                .onChange(of: viewModel.messages.count) { _ in
                    if let last = viewModel.messages.last {
                        withAnimation {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }

            Divider()

            // Input bar
            HStack(spacing: 12) {
                TextField("Ask something…", text: $viewModel.inputText)
                    .padding(12)
                    .background(Color(.systemGray6))
                    .cornerRadius(20)

                Button {
                    viewModel.sendMessage()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .foregroundColor(.white)
                        .padding(12)
                        .background(viewModel.inputText.isEmpty ? Color.gray : Color.blue)
                        .clipShape(Circle())
                }
                .disabled(viewModel.inputText.isEmpty)
            }
            .padding()
            .background(Color(.systemBackground))
        }
        .navigationTitle("EduAI")
        .navigationBarTitleDisplayMode(.inline)
    }
}

