//
//  ExplainConceptView.swift
//  AITutor
//
//  Created by susmita on 19/09/25.
//

import SwiftUI

struct ExplainConceptView: View {
    @State private var topic: String = ""
    @State private var explanation: String = ""
    @State private var isLoading: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {
            
            // Header
            VStack(spacing: 8) {
                Text("Explain a Concept")
                    .font(.largeTitle.bold())
                    .foregroundStyle(LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing))
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Text("Enter any topic and I’ll break it down simply.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal)
            .padding(.top, 10)
            
            // TextField with neumorphic style
            HStack {
                TextField("e.g. Photosynthesis", text: $topic)
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
                    .font(.headline)
                
                Button(action: generateExplanation) {
                    Image(systemName: "sparkles")
                        .font(.title2)
                        .foregroundColor(.white)
                        .padding()
                        .background(
                            LinearGradient(colors: [.purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .clipShape(Circle())
                        .shadow(radius: 6)
                        .scaleEffect(isLoading ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 0.4).repeatForever(autoreverses: true), value: isLoading)
                }
            }
            .padding(.horizontal)
            
            // Result Section
            ScrollView {
                if isLoading {
                    VStack(spacing: 12) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                            .scaleEffect(1.5)
                        Text("Thinking...")
                            .font(.headline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 40)
                } else if !explanation.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Explanation")
                            .font(.title2.bold())
                            .foregroundColor(.primary)
                        
                        Text(explanation)
                            .font(.body)
                            .padding()
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                            .shadow(radius: 4)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                            .animation(.spring(), value: explanation)
                    }
                    .padding()
                } else {
                    Spacer()
                }
            }
            
            Spacer()
        }
        .padding(.top)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func generateExplanation() {
        guard !topic.isEmpty else { return }
        isLoading = true
        explanation = ""
        
        // Simulated AI delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                explanation = "🔎 **\(topic.capitalized)** is a process where plants convert sunlight into energy using chlorophyll. It helps produce oxygen and glucose, which are vital for life on Earth."
                isLoading = false
            }
        }
    }
}

#Preview {
    NavigationView {
        ExplainConceptView()
    }
}

