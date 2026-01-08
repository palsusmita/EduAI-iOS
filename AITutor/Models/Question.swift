//
//  Question.swift
//  AITutor
//
//  Created by susmita on 07/01/26.
//

import Foundation

struct Question: Identifiable {
    let id = UUID()
    let question: String
    let options: [String]
    let answer: String   // "A", "B", "C", "D"

    var correctOption: String? {
        let indexMap = ["A": 0, "B": 1, "C": 2, "D": 3]
        guard
            let index = indexMap[answer],
            options.indices.contains(index)
        else {
            return nil
        }
        return options[index]
    }
}
