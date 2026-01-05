//
//  ProgressViewScreen.swift
//  AITutor
//
//  Created by susmita on 19/09/25.
//

import SwiftUI

struct ProgressViewScreen: View {
    @State private var dailyProgress: Double = 0.65
    @State private var streak: Int = 7
    @State private var quizScores: [Double] = [0.8, 0.6, 0.9, 0.75, 0.95, 0.7, 0.85]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                
                // Header
                HStack {
                    Text("📈 Progress")
                        .font(.largeTitle.bold())
                    Spacer()
                }
                .padding(.horizontal)
                
                // Daily Goal Ring
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                            .frame(width: 160, height: 160)
                        
                        Circle()
                            .trim(from: 0, to: dailyProgress)
                            .stroke(
                                AngularGradient(
                                    gradient: Gradient(colors: [.blue, .purple, .pink]),
                                    center: .center
                                ),
                                style: StrokeStyle(lineWidth: 20, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .frame(width: 160, height: 160)
                            .animation(.easeInOut(duration: 1), value: dailyProgress)
                        
                        VStack {
                            Text("\(Int(dailyProgress * 100))%")
                                .font(.largeTitle.bold())
                            Text("Daily Goal")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(.top, 10)
                
                // Streak Card
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("🔥 Streak")
                            .font(.headline)
                        Text("You’ve studied for \(streak) days in a row!")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Text("\(streak) Days")
                        .font(.title.bold())
                        .padding(12)
                        .background(
                            LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .shadow(radius: 4)
                }
                .padding()
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
                .padding(.horizontal)
                
                // Quiz Performance Chart
                VStack(alignment: .leading, spacing: 16) {
                    Text("📝 Quiz Performance")
                        .font(.headline)
                    
                    HStack(alignment: .bottom, spacing: 12) {
                        ForEach(quizScores.indices, id: \.self) { i in
                            VStack {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(
                                        LinearGradient(colors: [.purple, .blue], startPoint: .top, endPoint: .bottom)
                                    )
                                    .frame(width: 28, height: CGFloat(quizScores[i]) * 120)
                                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: quizScores[i])
                                
                                Text("Q\(i+1)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .padding()
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
                .padding(.horizontal)
                
                Spacer()
            }
            .padding(.vertical)
        }
     //   .navigationBarHidden(true)
    }
}

#Preview {
    NavigationView {
        ProgressViewScreen()
    }
}

