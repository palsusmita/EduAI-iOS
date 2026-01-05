//
//  LibraryItem.swift
//  AITutor
//
//  Created by susmita on 19/09/25.
//

import SwiftUI

struct LibraryItem: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let description: String
    let date: Date
}

struct MyLibraryView: View {
    @State private var savedItems: [LibraryItem] = [
        LibraryItem(title: "Photosynthesis", description: "Plants convert sunlight into energy with chlorophyll.", date: Date()),
        LibraryItem(title: "Newton's Laws", description: "Three fundamental principles explaining motion and force.", date: Date().addingTimeInterval(-86400)),
        LibraryItem(title: "Pythagoras Theorem", description: "In a right triangle, a² + b² = c².", date: Date().addingTimeInterval(-172800))
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("📚 My Library")
                    .font(.largeTitle.bold())
                Spacer()
                Button(action: addDummyItem) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.blue)
                        .shadow(radius: 3)
                }
            }
            .padding()
            
            if savedItems.isEmpty {
                // Empty State
                VStack(spacing: 20) {
                    Image(systemName: "tray")
                        .font(.system(size: 60))
                        .foregroundColor(.gray.opacity(0.5))
                        .scaleEffect(1.1)
                        .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: savedItems.isEmpty)
                    
                    Text("No saved concepts yet")
                        .font(.title3.bold())
                        .foregroundColor(.gray)
                    Text("Explanations you save will appear here for quick revision.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 30)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                // Library List
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(savedItems) { item in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(item.title)
                                        .font(.headline)
                                    Spacer()
                                    Text(item.date, style: .date)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                
                                Text(item.description)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                                
                                HStack {
                                    Spacer()
                                    Button(action: { deleteItem(item) }) {
                                        Label("Delete", systemImage: "trash")
                                            .font(.caption.bold())
                                            .padding(6)
                                            .background(Color.red.opacity(0.15), in: RoundedRectangle(cornerRadius: 8))
                                            .foregroundColor(.red)
                                    }
                                }
                            }
                            .padding()
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                            .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                            .animation(.spring(), value: savedItems)
                        }
                    }
                    .padding()
                }
            }
        }
      //  .navigationBarHidden(true)
    }
    
    private func addDummyItem() {
        withAnimation {
            savedItems.insert(
                LibraryItem(
                    title: "New Concept",
                    description: "This is a newly saved explanation from AI.",
                    date: Date()
                ),
                at: 0
            )
        }
    }
    
    private func deleteItem(_ item: LibraryItem) {
        withAnimation {
            savedItems.removeAll { $0.id == item.id }
        }
    }
}

#Preview {
    NavigationView {
        MyLibraryView()
    }
}

