//
//  ChatAreaView.swift
//  sigdesk
//
//  Created by KIET9 on 03/02/26.
//

import SwiftUI

struct ChatAreaView: View {
    @EnvironmentObject var groupStore: GroupStore
    @EnvironmentObject var chatStore: ChatStore
    @EnvironmentObject var authStore: AuthStore
    
    var body: some View {
        VStack(spacing: 0) {
            if let groupId = groupStore.activeGroupId {
                // Chat Header
                ChatHeaderView()
                
                Divider()
                
                // Messages
                MessageListView(groupId: groupId)
                
                Divider()
                
                // Input
                ChatInputView(groupId: groupId)
            } else {
                // No group selected
                VStack(spacing: 16) {
                    Image(systemName: "message")
                        .font(.system(size: 60))
                        .foregroundColor(.secondary)
                    
                    Text("Select a channel to start messaging")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle(groupStore.activeGroup?.name ?? "Chat")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    authStore.logout()
                }) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                }
            }
        }
    }
}

struct ChatHeaderView: View {
    @EnvironmentObject var groupStore: GroupStore
    @EnvironmentObject var chatStore: ChatStore
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                if let group = groupStore.activeGroup {
                    Text(group.name)
                        .font(.headline)
                    
                    if let description = group.description, !description.isEmpty {
                        Text(description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            // Typing indicator
            if let groupId = groupStore.activeGroupId,
               !chatStore.getTypingUsers(for: groupId).isEmpty {
                HStack(spacing: 4) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 6, height: 6)
                            .animation(
                                Animation.easeInOut(duration: 0.6)
                                    .repeatForever()
                                    .delay(Double(index) * 0.2),
                                value: true
                            )
                    }
                    Text("typing...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
    }
}
