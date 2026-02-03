//
//  SocketService.swift
//  sigdesk
//
//  Created by KIET9 on 03/02/26.
//

import Foundation

class SocketService: NSObject {
    static let shared = SocketService()
    
    private var webSocketTask: URLSessionWebSocketTask?
    private var isConnected = false
    private var messageHandlers: [String: [(Any) -> Void]] = [:]
    private var reconnectTimer: Timer?
    private var token: String?
    
    private override init() {
        super.init()
    }
    
    // MARK: - Connection
    func connect(token: String) {
        guard !isConnected else { return }
        
        self.token = token
        
        guard let url = URL(string: Config.socketURL) else { return }
        
        let session = URLSession(configuration: .default, delegate: self, delegateQueue: OperationQueue())
        webSocketTask = session.webSocketTask(with: url)
        webSocketTask?.resume()
        
        // Send auth after connection
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.sendAuth(token: token)
        }
        
        print("🔌 Socket connecting...")
        receiveMessage()
    }
    
    private func sendAuth(token: String) {
        let authMessage: [String: Any] = [
            "event": "authenticate",
            "token": token
        ]
        emit(event: "authenticate", data: authMessage)
    }
    
    func disconnect() {
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        isConnected = false
        reconnectTimer?.invalidate()
        print("🔌 Socket disconnected")
    }
    
    private func reconnect() {
        guard let token = token else { return }
        disconnect()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.connect(token: token)
        }
    }
    
    // MARK: - Emit Events
    func emit(event: String, data: [String: Any]) {
        guard isConnected else {
            print("⚠️ Socket not connected, cannot send: \(event)")
            return
        }
        
        let message: [String: Any] = [
            "event": event,
            "data": data
        ]
        
        if let jsonData = try? JSONSerialization.data(withJSONObject: message),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            let socketMessage = URLSessionWebSocketTask.Message.string(jsonString)
            webSocketTask?.send(socketMessage) { error in
                if let error = error {
                    print("❌ Socket send error: \(error)")
                }
            }
        }
    }
    
    // MARK: - Listen Events
    func on(event: String, handler: @escaping (Any) -> Void) {
        if messageHandlers[event] == nil {
            messageHandlers[event] = []
        }
        messageHandlers[event]?.append(handler)
    }
    
    func off(event: String) {
        messageHandlers[event] = nil
    }
    
    private func receiveMessage() {
        webSocketTask?.receive { [weak self] result in
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    self?.handleMessage(text)
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8) {
                        self?.handleMessage(text)
                    }
                @unknown default:
                    break
                }
                self?.receiveMessage()
                
            case .failure(let error):
                print("❌ Socket receive error: \(error)")
                self?.isConnected = false
                self?.reconnect()
            }
        }
    }
    
    private func handleMessage(_ text: String) {
        guard let data = text.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let event = json["event"] as? String else {
            return
        }
        
        let eventData = json["data"] ?? json
        
        DispatchQueue.main.async { [weak self] in
            self?.messageHandlers[event]?.forEach { handler in
                handler(eventData)
            }
        }
    }
    
    // MARK: - Convenience Methods
    func joinGroup(groupId: String) {
        emit(event: "join-group", data: ["groupId": groupId])
        print("📥 Joined group: \(groupId)")
    }
    
    func leaveGroup(groupId: String) {
        emit(event: "leave-group", data: ["groupId": groupId])
        print("📤 Left group: \(groupId)")
    }
    
    func sendMessage(groupId: String, content: String, type: String = "text") {
        emit(event: "send-message", data: [
            "groupId": groupId,
            "content": content,
            "type": type
        ])
    }
    
    func sendTyping(groupId: String, isTyping: Bool) {
        emit(event: "typing", data: [
            "groupId": groupId,
            "isTyping": isTyping
        ])
    }
    
    func joinProject(projectId: String) {
        emit(event: "join-project", data: ["projectId": projectId])
    }
}

// MARK: - URLSessionWebSocketDelegate
extension SocketService: URLSessionWebSocketDelegate {
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) {
        print("✅ Socket connected")
        isConnected = true
    }
    
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) {
        print("⚠️ Socket closed: \(closeCode)")
        isConnected = false
        reconnect()
    }
}
