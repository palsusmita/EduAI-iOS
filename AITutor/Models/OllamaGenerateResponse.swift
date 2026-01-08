//
//  OllamaGenerateResponse.swift
//  AITutor
//
//  Created by susmita on 08/01/26.
//
import Foundation

struct OllamaGenerateResponse: Decodable {
    let response: String
    let done: Bool?
}
