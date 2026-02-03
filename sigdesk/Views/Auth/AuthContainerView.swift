//
//  AuthContainerView.swift
//  sigdesk
//
//  Created by KIET9 on 03/02/26.
//

import SwiftUI

struct AuthContainerView: View {
    @State private var showingLogin = true
    
    var body: some View {
        VStack(spacing: 0) {
            // App Logo/Title
            VStack(spacing: 16) {
                Image(systemName: "message.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                Text("SignalDesk")
                    .font(.largeTitle)
                    .fontWeight(.bold)
            }
            .padding(.top, 60)
            .padding(.bottom, 40)
            
            // Auth Form
            if showingLogin {
                LoginView()
            } else {
                SignupView()
            }
            
            Spacer()
            
            // Toggle Button
            Button(action: {
                withAnimation {
                    showingLogin.toggle()
                }
            }) {
                HStack {
                    Text(showingLogin ? "Don't have an account?" : "Already have an account?")
                        .foregroundColor(.secondary)
                    
                    Text(showingLogin ? "Sign up" : "Sign in")
                        .foregroundColor(.blue)
                        .fontWeight(.semibold)
                }
                .padding()
            }
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

#Preview {
    AuthContainerView()
        .environmentObject(AuthStore())
}
