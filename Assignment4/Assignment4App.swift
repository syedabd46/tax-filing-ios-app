//
//  Assignment4App.swift
//  Assignment4
//
//  Created by Syed on 2025-11-28.
//

import SwiftUI

@main
struct Assignment4App: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var authViewModel = AuthViewModel()

    init() {
        CoreDataHelper.seedAdminIfNeeded()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(authViewModel)
        }
    }
}

