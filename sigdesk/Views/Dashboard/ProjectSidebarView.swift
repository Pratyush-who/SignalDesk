//
//  ProjectSidebarView.swift
//  sigdesk
//
//  Created by KIET9 on 03/02/26.
//

import SwiftUI

struct ProjectSidebarView: View {
    @EnvironmentObject var projectStore: ProjectStore
    @EnvironmentObject var groupStore: GroupStore
    @Binding var showCreateProject: Bool
    
    var body: some View {
        List {
            Section {
                ForEach(projectStore.projects) { project in
                    Button(action: {
                        projectStore.setActiveProject(id: project.id)
                        Task {
                            await groupStore.fetchGroups(projectId: project.id)
                        }
                    }) {
                        HStack {
                            Circle()
                                .fill(Color(hex: project.accentColor ?? "#7C3AED"))
                                .frame(width: 12, height: 12)
                            
                            Text(project.name)
                                .fontWeight(projectStore.activeProjectId == project.id ? .semibold : .regular)
                            
                            Spacer()
                            
                            if projectStore.activeProjectId == project.id {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            } header: {
                HStack {
                    Text("Projects")
                    Spacer()
                    Button(action: { showCreateProject = true }) {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
        }
        .navigationTitle("SignalDesk")
        .frame(minWidth: 200, idealWidth: 250)
    }
}

// Color hex extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
