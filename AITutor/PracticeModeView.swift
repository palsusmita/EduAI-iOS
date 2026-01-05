//
//  PracticeModeView.swift
//  AITutor
//
//  Created by susmita on 19/09/25.
//

import SwiftUI

struct PracticeModeView: View {
    @State private var currentQuestion = 0
    @State private var selectedOption: String? = nil
    @State private var showResult = false
    @State private var score = 0
    @State private var animateCard = false
    @State private var questions: [Question] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    private let service = OpenAIService()

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.blue.opacity(0.7), Color.purple.opacity(0.7)],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            if isLoading {
                ProgressView("Loading Questions...")
                    .foregroundColor(.white)
                    .scaleEffect(1.2)
            } else if let errorMessage = errorMessage {
                VStack {
                    Text("⚠️ Error")
                        .font(.title2.bold())
                        .foregroundColor(.red)
                    Text(errorMessage)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                    
                    Button("Retry") {
                        loadQuestions()
                    }
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding()
            } else if !questions.isEmpty {
                VStack(spacing: 20) {
                    // Score & Progress
                    HStack {
                        Text("Score: \(score)")
                            .font(.headline)
                            .foregroundColor(.white)
                        Spacer()
                        Text("Q \(currentQuestion + 1)/\(questions.count)")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    Spacer()
                    
                    // Question Card
                    VStack(spacing: 20) {
                        Text(questions[currentQuestion].question)
                            .font(.title2.bold())
                            .foregroundColor(.black)
                            .multilineTextAlignment(.center)
                            .padding()
                        
                        VStack(spacing: 15) {
                            ForEach(questions[currentQuestion].options, id: \.self) { option in
                                OptionButton(
                                    option: option,
                                    isSelected: selectedOption == option,
                                    isCorrect: option == questions[currentQuestion].answer,
                                    showResult: showResult
                                ) {
                                    selectAnswer(option)
                                }
                            }
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.white)
                    .cornerRadius(24)
                    .shadow(radius: 10)
                    .scaleEffect(animateCard ? 1 : 0.9)
                    .opacity(animateCard ? 1 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7), value: animateCard)
                    .onAppear { animateCard = true }
                    
                    Spacer()
                    
                    // Next Button
                    if showResult {
                        Button(action: nextQuestion) {
                            Text(currentQuestion == questions.count - 1 ? "Finish" : "Next Question")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.green)
                                .cornerRadius(16)
                                .shadow(radius: 5)
                        }
                        .padding(.horizontal, 40)
                        .transition(.move(edge: .bottom))
                        .animation(.easeInOut, value: showResult)
                    }
                }
                .padding()
            }
        }
        .onAppear {
            loadQuestions()
        }
    }
    
    // MARK: - Functions
    private func loadQuestions() {
        isLoading = true
        errorMessage = nil
        Task {
            do {
                questions = try await service.generatePracticeQuestions(for: "Computer")
                isLoading = false
            } catch {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    private func selectAnswer(_ option: String) {
        guard !showResult else { return }
        selectedOption = option
        showResult = true
        if option == questions[currentQuestion].answer {
            score += 1
        }
    }
    
    private func nextQuestion() {
        if currentQuestion < questions.count - 1 {
            currentQuestion += 1
            selectedOption = nil
            showResult = false
            animateCard = false
            withAnimation {
                animateCard = true
            }
        } else {
            // End of quiz → reset or show summary
            currentQuestion = 0
            score = 0
            selectedOption = nil
            showResult = false
            loadQuestions() // refresh new set of questions
        }
    }
}

// MARK: - Question Model
struct Question: Identifiable, Codable {
    let id = UUID()
    let question: String
    let options: [String]
    let answer: String
}

// MARK: - Option Button
struct OptionButton: View {
    let option: String
    let isSelected: Bool
    let isCorrect: Bool
    let showResult: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(option)
                .font(.body.bold())
                .foregroundColor(.black)
                .padding()
                .frame(maxWidth: .infinity)
                .background(backgroundColor)
                .cornerRadius(12)
                .shadow(radius: 3)
        }
        .disabled(showResult)
        .animation(.easeInOut, value: showResult)
    }
    
    private var backgroundColor: Color {
        if showResult {
            if isSelected {
                return isCorrect ? .green.opacity(0.7) : .red.opacity(0.7)
            } else if isCorrect {
                return .green.opacity(0.5)
            }
        }
        return Color.gray.opacity(0.2)
    }
}

#Preview {
    PracticeModeView()
}
