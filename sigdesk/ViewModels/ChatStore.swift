//
//  ChatStore.swift
//  sigdesk
//
//  Created by KIET9 on 03/02/26.
//

import Foundation
import SwiftUI

@MainActor
class ChatStore: ObservableObject {
    @Published var messages: [String: [Message]] = [:]
    @Published var typingUsers: [String: [String]] = [:]
    @Published var aiProcessing: [String: Bool] = [:]
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let messageService = MessageService.shared
    private let socketService = SocketService.shared
    
    init() {
        setupSocketListeners()
    }
    
    func getMessages(for groupId: String) -> [Message] {
        messages[groupId] ?? []
    }
    
    func getTypingUsers(for groupId: String) -> [String] {
        typingUsers[groupId] ?? []
    }
    
    func isAIThinking(for groupId: String) -> Bool {
        aiProcessing[groupId] ?? false
    }
    
    func fetchMessages(groupId: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            let fetchedMessages = try await messageService.getByGroup(groupId: groupId)
            messages[groupId] = fetchedMessages
        } catch {
            errorMessage = "Failed to fetch messages: \(error.localizedDescription)"
        }
    }
    
    func sendMessage(groupId: String, content: String, type: String = "text") {
        socketService.sendMessage(groupId: groupId, content: content, type: type)
    }
    
    func sendTyping(groupId: String, isTyping: Bool) {
        socketService.sendTyping(groupId: groupId, isTyping: isTyping)
    }
    
    func clearMessages(for groupId: String) {
        messages[groupId] = nil
    }
    
    private func setupSocketListeners() {
        // New message
        socketService.on(event: "new-message") { [weak self] data in
            guard let self = self,
                  let messageData = data as? [String: Any],
                  let jsonData = try? JSONSerialization.data(withJSONObject: messageData),
                  let message = try? JSONDecoder().decode(Message.self, from: jsonData) else {
                return
            }
            
            Task { @MainActor in
                if self.messages[message.groupId] == nil {
                    self.messages[message.groupId] = []
                }
                self.messages[message.groupId]?.append(message)
            }
        }
        
        // Typing indicator
        socketService.on(event: "user-typing") { [weak self] data in
            guard let self = self,
                  let typingData = data as? [String: Any],
                  let groupId = typingData["groupId"] as? String,
                  let userId = typingData["userId"] as? String,
                  let isTyping = typingData["isTyping"] as? Bool else {
                return
            }
            
            Task { @MainActor in
                if self.typingUsers[groupId] == nil {
                    self.typingUsers[groupId] = []
                }
                
                if isTyping {
                    if !self.typingUsers[groupId]!.contains(userId) {
                        self.typingUsers[groupId]?.append(userId)
                    }
                } else {
                    self.typingUsers[groupId]?.removeAll { $0 == userId }
                }
            }
        }
        
        // AI status
        socketService.on(event: "ai-status") { [weak self] data in
            guard let self = self,
                  let statusData = data as? [String: Any],
                  let groupId = statusData["groupId"] as? String,
                  let isThinking = statusData["isThinking"] as? Bool else {
                return
            }
            
            Task { @MainActor in
                self.aiProcessing[groupId] = isThinking
            }
        }
        
        // Signals updated (AI analysis complete)
        socketService.on(event: "signals-updated") { data in
            print("📊 Signals updated: \(data)")
            // Can show notification here
        }
    }
}
