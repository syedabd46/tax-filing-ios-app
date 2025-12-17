//
//  RootView.swift
//  Assignment4
//
//  Created by Syed on 2025-11-28.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        if let user = authViewModel.currentUser {
            if user.isAdmin {
                AdminHomeView()
            } else {
                CustomerHomeView(user: user)
            }
        } else {
            AuthContainerView()
        }
    }
}

#Preview {
    RootView()
        .environmentObject(AuthViewModel())
}

