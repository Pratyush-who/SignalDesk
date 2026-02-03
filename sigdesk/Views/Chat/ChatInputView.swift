//
//  ChatInputView.swift
//  sigdesk
//
//  Created by KIET9 on 03/02/26.
//

import SwiftUI

struct ChatInputView: View {
    let groupId: String
    
    @EnvironmentObject var chatStore: ChatStore
    @State private var messageText = ""
    @State private var isTyping = false
    @FocusState private var isFocused: Bool
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            // Text input
            TextField("Type a message...", text: $messageText, axis: .vertical)
                .textFieldStyle(.plain)
                .padding(12)
                .background(Color.secondary.opacity(0.1))
                .cornerRadius(20)
                .focused($isFocused)
                .lineLimit(1...5)
                .onChange(of: messageText) { oldValue, newValue in
                    handleTypingChange(newValue)
                }
                .onSubmit {
                    sendMessage()
                }
            
            // Send button
            Button(action: sendMessage) {
                Image(systemName: "paperplane.fill")
                    .foregroundColor(.white)
                    .padding(12)
                    .background(messageText.isEmpty ? Color.gray : Color.blue)
                    .clipShape(Circle())
            }
            .disabled(messageText.isEmpty)
        }
        .padding()
    }
    
    private func handleTypingChange(_ text: String) {
        let shouldBeTyping = !text.isEmpty
        if shouldBeTyping != isTyping {
            isTyping = shouldBeTyping
            chatStore.sendTyping(groupId: groupId, isTyping: shouldBeTyping)
        }
    }
    
    private func sendMessage() {
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        chatStore.sendMessage(groupId: groupId, content: messageText)
        messageText = ""
        
        // Stop typing indicator
        if isTyping {
            isTyping = false
            chatStore.sendTyping(groupId: groupId, isTyping: false)
        }
    }
}
