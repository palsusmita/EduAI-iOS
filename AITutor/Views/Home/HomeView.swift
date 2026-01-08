//
//  HomeView.swift
//  AITutor
//
//  Created by susmita on 19/09/25.
//

import SwiftUI

struct HomeScreen: View {
    @State private var username: String = "Susmita"
    
    // Menu items
    let menuItems: [MenuItem] = [
        MenuItem(title: "Ask AI Tutor", icon: "message.fill", color: .blue),
        MenuItem(title: "Practice Mode", icon: "pencil.and.outline", color: .green),
        MenuItem(title: "Explain Concept", icon: "lightbulb.fill", color: .orange),
        MenuItem(title: "My Library", icon: "book.fill", color: .purple),
        MenuItem(title: "Progress", icon: "chart.bar.fill", color: .pink)
    ]
    
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(colors: [Color.purple.opacity(0.6), Color.blue.opacity(0.6)],
                               startPoint: .topLeading,
                               endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        
                        // Greeting
                        Text("👋 Hello, \(username)")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.top, 40)
                        
                        Text("What would you like to learn today?")
                            .font(.system(size: 18))
                            .foregroundColor(.white.opacity(0.9))
                        
                        // Grid Menu
                        LazyVGrid(columns: columns, spacing: 20) {
                            ForEach(menuItems) { item in
                                NavigationLink(
                                    destination: {
                                        if item.title == "Ask AI Tutor" {
                                            ChatView()
                                        } else if item.title == "Practice Mode" {
                                            PracticeModeView()
                                        }else if item.title == "Explain Concept"{
                                            ExplainConceptView()
                                        }else if item.title == "My Library" {
                                            MyLibraryView()
                                        }else if item.title == "Progress"{
                                            ProgressViewScreen()
                                        }
                                    },
                                    label: {
                                        HomeCard(item: item)
                                    }
                                )
                            }
                        }
                        .padding(.top, 20)
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    HomeScreen()
}

