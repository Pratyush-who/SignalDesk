//
//  DashboardView.swift
//  sigdesk
//
//  Created by KIET9 on 03/02/26.
//

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var authStore: AuthStore
    @EnvironmentObject var projectStore: ProjectStore
    @EnvironmentObject var groupStore: GroupStore
    @EnvironmentObject var chatStore: ChatStore
    
    var body: some View {
        MainDashboardView()
            .onAppear {
                // Connect socket when dashboard appears
                if let token = authStore.token {
                    SocketService.shared.connect(token: token)
                }
            }
    }
}

#Preview {
    DashboardView()
        .environmentObject(AuthStore())
        .environmentObject(ProjectStore())
        .environmentObject(GroupStore())
        .environmentObject(ChatStore())
}
