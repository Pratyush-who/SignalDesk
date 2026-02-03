//
//  Config.swift
//  sigdesk
//
//  Created by KIET9 on 03/02/26.
//

import Foundation

struct Config {
    // ⚠️ PASTE YOUR URLS HERE FROM YOUR .env FILE:
    // Replace these localhost values with your actual backend URLs
    
    static let apiURL = "http://localhost:3000"
    static let socketURL = "http://localhost:3001"
    static let aiServiceURL = "http://localhost:8000"
    
    // Example from TypeScript .env:
    // static let apiURL = "https://your-api-url.com"
    // static let socketURL = "wss://your-socket-url.com"
    // static let aiServiceURL = "https://your-ai-service-url.com"
}
