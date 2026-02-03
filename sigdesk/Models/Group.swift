//
//  Group.swift
//  sigdesk
//
//  Created by KIET9 on 03/02/26.
//

import Foundation

struct Group: Codable, Identifiable, Equatable {
    let id: String
    let projectId: String
    let name: String
    let description: String?
    let isPrivate: Bool?
    let type: String? // "channel" or "dm"
    let members: [String]
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case projectId, name, description, isPrivate, type, members, createdAt
    }
}

struct GroupsResponse: Codable {
    let groups: [Group]
}

struct GroupResponse: Codable {
    let group: Group
}
