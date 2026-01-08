//
//  HomeCard.swift
//  AITutor
//
//  Created by susmita on 19/09/25.
//

import SwiftUI

struct HomeCard: View {
    let item: MenuItem
    @State private var animate = false
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: item.icon)
                .font(.system(size: 40))
                .foregroundColor(.white)
                .scaleEffect(animate ? 1.1 : 1.0)
                .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: animate)
            
            Text(item.title)
                .font(.headline)
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, minHeight: 140)
        .background(item.color.gradient)
        .cornerRadius(20)
        .shadow(color: item.color.opacity(0.5), radius: 8, x: 0, y: 5)
        .onAppear {
            animate = true
        }
    }
}
