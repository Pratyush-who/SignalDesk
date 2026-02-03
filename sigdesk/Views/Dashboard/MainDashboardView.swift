//
//  MainDashboardView.swift
//  sigdesk
//
//  Created by KIET9 on 03/02/26.
//

import SwiftUI

struct MainDashboardView: View {
    @EnvironmentObject var authStore: AuthStore
    @EnvironmentObject var projectStore: ProjectStore
    @EnvironmentObject var groupStore: GroupStore
    @EnvironmentObject var chatStore: ChatStore
    
    @State private var showCreateProject = false
    @State private var showCreateGroup = false
    
    var body: some View {
        NavigationView {
            // Project Sidebar
            ProjectSidebarView(showCreateProject: $showCreateProject)
            
            // Group Sidebar
            GroupSidebarView(showCreateGroup: $showCreateGroup)
            
            // Chat Area
            ChatAreaView()
        }
        .navigationViewStyle(.columns)
        .task {
            await projectStore.fetchProjects()
        }
        .sheet(isPresented: $showCreateProject) {
            CreateProjectModal()
        }
        .sheet(isPresented: $showCreateGroup) {
            if let projectId = projectStore.activeProjectId {
                CreateGroupModal(projectId: projectId)
            }
        }
    }
}

#Preview {
    MainDashboardView()
        .environmentObject(AuthStore())
        .environmentObject(ProjectStore())
        .environmentObject(GroupStore())
        .environmentObject(ChatStore())
}
