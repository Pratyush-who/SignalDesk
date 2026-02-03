//
//  Project.swift
//  sigdesk
//
//  Created by KIET9 on 03/02/26.
//

import Foundation

struct Project: Codable, Identifiable, Equatable {
    let id: String
    let projectId: String
    let name: String
    let description: String?
    let owner: String?
    let members: [String]
    let accentColor: String?
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case projectId, name, description, owner, members, accentColor, createdAt
    }
}

struct ProjectsResponse: Codable {
    let projects: [Project]
}

struct ProjectResponse: Codable {
    let project: Project
}
