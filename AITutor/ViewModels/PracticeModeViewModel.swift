//
//  PracticeModeViewModel.swift
//  AITutor
//
//  Created by susmita on 07/01/26.
//

import Foundation

// Lightweight protocol for question generation.
protocol PracticeQuestionsService {
    func generatePracticeQuestions(for subject: String) async throws -> [Question]
}

final class PracticeModeViewModel: ObservableObject {

    @Published var currentQuestion: Int = 0
    @Published var selectedOption: String? = nil
    @Published var showResult: Bool = false
    @Published var score: Int = 0
    @Published var animateCard: Bool = false
    @Published var questions: [Question] = []
    @Published var isLoading: Bool = true
    @Published var errorMessage: String?
    @Published var showFinishAlert: Bool = false

    private let service: PracticeQuestionsService

    init(service: PracticeQuestionsService = OllamaPracticeQuestionService()) {
        self.service = service
    }

    func loadQuestions(subject: String) {
        isLoading = true
        errorMessage = nil
        Task {
            do {
                let result = try await service.generatePracticeQuestions(for: subject)
                await MainActor.run {
                    self.questions = result
                    self.currentQuestion = 0
                    self.selectedOption = nil
                    self.showResult = false
                    self.score = 0
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }

    func selectAnswer(_ option: String) {
        guard !showResult else { return }
        selectedOption = option
        showResult = true
        if option == questions[currentQuestion].correctOption {
            score += 1
        }
    }

    func nextQuestion() {
        if currentQuestion < questions.count - 1 {
            currentQuestion += 1
            selectedOption = nil
            showResult = false
            animateCard = false
            Task { @MainActor in
                self.animateCard = true
            }
        } else {
            showFinishAlert = true
        }
    }
    func restartPractice() {
        currentQuestion = 0
        score = 0
        selectedOption = nil
        showResult = false
        showFinishAlert = false
    }

}

//extension OllamaPracticeQuestionService: PracticeQuestionsService {}
