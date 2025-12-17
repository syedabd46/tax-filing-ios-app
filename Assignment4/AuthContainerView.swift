//
//  AuthContainerView.swift
//  Assignment4
//
//  Created by Syed on 2025-11-28.
//

import SwiftUI

struct AuthContainerView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showLogin = true
    
    var body: some View {
        NavigationStack {
            VStack {
                Picker("Mode", selection: $showLogin) {
                    Text("Login").tag(true)
                    Text("Register").tag(false)
                }
                .pickerStyle(.segmented)
                .padding()
                
                if showLogin {
                    LoginView()
                } else {
                    RegistrationView()
                }
            }
            .navigationTitle("Tax Filing App")
        }
        .onChange(of: showLogin) {
            authViewModel.errorMessage = ""
        }
    }
}

#Preview {
    AuthContainerView()
        .environmentObject(AuthViewModel())
}
