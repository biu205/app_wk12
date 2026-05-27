//
//  ChatModel.swift
//  wk12_hw
//
//  Created by Biu on 2026/5/18.
//

import Foundation

struct ChatMessage: Identifiable, Equatable {
    let id = UUID()
    let role: MessageRole
    let content: String
    let timestamp = Date()
}

enum MessageRole {
    case user
    case assistant
    case system
}
