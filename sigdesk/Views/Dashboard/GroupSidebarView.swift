//
//  GroupSidebarView.swift
//  sigdesk
//
//  Created by KIET9 on 03/02/26.
//

import SwiftUI

struct GroupSidebarView: View {
    @EnvironmentObject var projectStore: ProjectStore
    @EnvironmentObject var groupStore: GroupStore
    @Binding var showCreateGroup: Bool
    
    var currentProjectGroups: [Group] {
        guard let projectId = projectStore.activeProjectId else { return [] }
        return groupStore.getGroupsByProject(projectId: projectId)
    }
    
    var body: some View {
        List {
            Section {
                ForEach(currentProjectGroups) { group in
                    Button(action: {
                        groupStore.setActiveGroup(id: group.id)
                    }) {
                        HStack {
                            Image(systemName: group.type == "dm" ? "person.2.fill" : "number")
                                .foregroundColor(.secondary)
                                .frame(width: 20)
                            
                            Text(group.name)
                                .fontWeight(groupStore.activeGroupId == group.id ? .semibold : .regular)
                            
                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                }
            } header: {
                HStack {
                    Text("Channels")
                    Spacer()
                    if projectStore.activeProjectId != nil {
                        Button(action: { showCreateGroup = true }) {
                            Image(systemName: "plus.circle.fill")
                        }
                    }
                }
            }
        }
        .navigationTitle(projectStore.activeProject?.name ?? "")
        .frame(minWidth: 200, idealWidth: 250)
    }
}
