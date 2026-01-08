//
//  PracticeModeView.swift
//  AITutor
//
//  Created by susmita on 19/09/25.
//

import SwiftUI

struct PracticeModeView: View {

    // MARK: - ViewModel
    @StateObject private var viewModel = PracticeModeViewModel()

    // MARK: - Persistent Subject
    @AppStorage("practiceSubject") private var selectedSubject: String = "Computer"

    // MARK: - Subjects
    private let subjects: [String] = [
        "Computer", "Math", "Science", "History", "English"
    ]

    // MARK: - Body
    var body: some View {
        ZStack {
            backgroundView

            mainContent
        }
        .safeAreaInset(edge: .top) {
            subjectPickerHeader
        }
        .onAppear {
            viewModel.loadQuestions(subject: selectedSubject)
        }
        .alert("Practice Completed 🎉", isPresented: $viewModel.showFinishAlert) {
            Button("Start Again") {
                viewModel.restartPractice()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Your score is \(viewModel.score) out of \(viewModel.questions.count)")
        }

    }
}

private func pillText(_ text: String) -> some View {
    Text(text)
        .font(.subheadline.bold())
        .foregroundColor(.white)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.25))
        .cornerRadius(14)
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
                .cornerRadius(14)
                .scaleEffect(isSelected ? 0.97 : 1)
                .shadow(color: .black.opacity(0.1), radius: 4, y: 4)
        }
        .disabled(showResult)
        .animation(.spring(), value: showResult)
    }

    private var backgroundColor: Color {
        if showResult {
            if isSelected {
                return isCorrect ? Color.green.opacity(0.75) : Color.red.opacity(0.75)
            } else if isCorrect {
                return Color.green.opacity(0.4)
            }
        }
        return Color.gray.opacity(0.2)
    }
}

private extension PracticeModeView {
    var backgroundView: some View {
        LinearGradient(
            colors: [
                Color(#colorLiteral(red: 0.38, green: 0.55, blue: 0.98, alpha: 1)),
                Color(#colorLiteral(red: 0.55, green: 0.36, blue: 0.97, alpha: 1))
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}
private extension PracticeModeView {
    var subjectPickerHeader: some View {
        HStack {
            Text("📘 Subject")
                .font(.headline.bold())
                .foregroundColor(.white)

            Spacer()

            Picker("Subject", selection: $selectedSubject) {
                ForEach(subjects, id: \.self) {
                    Text($0)
                }
            }
            .pickerStyle(.menu)
            .tint(.white)
            .onChange(of: selectedSubject) {
                viewModel.loadQuestions(subject: $0)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(18)
        .padding(.horizontal)
        .padding(.bottom, 8)
    }
}
private extension PracticeModeView {
    var mainContent: some View {
        Group {
            if viewModel.isLoading {
                ProgressView("Loading Questions...")
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.3)

            } else if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.white)
                    .padding()

            } else if !viewModel.questions.isEmpty {
                quizContent

            } else {
                Text("No questions available")
                    .foregroundColor(.white)
            }
        }
        .padding(.top, 20) // space below subject header
    }
}
private extension PracticeModeView {
    var quizContent: some View {
        VStack(spacing: 20) {

            // Score & progress
            HStack {
                pillText("⭐ Score: \(viewModel.score)")
                Spacer()
                pillText(
                    "Q \(viewModel.currentQuestion + 1)/\(viewModel.questions.count)"
                )
            }
            .padding(.horizontal)

            Spacer(minLength: 10)

            // Question Card
            VStack(spacing: 20) {
                Text(
                    viewModel.questions[viewModel.currentQuestion].question
                )
                .font(.title3.bold())
                .multilineTextAlignment(.center)
                .foregroundColor(.black)

                VStack(spacing: 14) {
                    ForEach(
                        viewModel.questions[viewModel.currentQuestion].options,
                        id: \.self
                    ) { option in
                        OptionButton(
                            option: option,
                            isSelected: viewModel.selectedOption == option,
                            isCorrect:
                                option ==
                                viewModel.questions[viewModel.currentQuestion].correctOption,
                            showResult: viewModel.showResult
                        ) {
                            viewModel.selectAnswer(option)
                        }
                    }
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(24)
            .shadow(radius: 10)

            Spacer()

            // Next button
            if viewModel.showResult {
                Button {
                    viewModel.nextQuestion()
                } label: {
                    Text(
                        viewModel.currentQuestion ==
                        viewModel.questions.count - 1
                        ? "Finish"
                        : "Next"
                    )
                    .font(.headline.bold())
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.green)
                    .cornerRadius(16)
                }
                .padding(.horizontal, 40)
            }
        }
        .padding(.bottom)
    }
}

#Preview {
    PracticeModeView()
}
