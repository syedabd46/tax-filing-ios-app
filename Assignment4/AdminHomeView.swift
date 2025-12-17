//
//  AdminHomeView.swift
//  Assignment4
//
//  Created by Syed on 2025-11-28.
//

import SwiftUI
import CoreData

struct AdminHomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.managedObjectContext) private var context
    
    @FetchRequest(
        entity: User.entity(),
        sortDescriptors: [
            NSSortDescriptor(keyPath: \User.name, ascending: true)
        ],
        predicate: NSPredicate(format: "isAdmin == NO"),
        animation: .default
    )
    private var customers: FetchedResults<User>
    
    @State private var showDeleteAlert = false
    @State private var pendingDeleteOffsets: IndexSet?
    @State private var showLogoutAlert = false
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(customers) { customer in
                    NavigationLink {
                        CustomerDetailView(customer: customer)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(customer.name ?? "Unknown")
                                .font(.headline)
                            Text(customer.phone ?? "")
                                .font(.subheadline)
                            Text(customer.city ?? "")
                                .font(.subheadline)
                            if let statusString = customer.status,
                               let status = ProcessStatus(rawValue: statusString) {
                                Text(status.displayName)
                                    .font(.caption)
                                    .padding(4)
                                    .background(status.color)
                                    .cornerRadius(6)
                            }
                        }
                        .padding(4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            Group {
                                if let statusString = customer.status,
                                   let status = ProcessStatus(rawValue: statusString) {
                                    status.color
                                } else {
                                    Color.yellow.opacity(0.2)
                                }
                            }
                        )
                        .cornerRadius(8)
                    }
                }
                .onDelete { indexSet in
                    pendingDeleteOffsets = indexSet
                    showDeleteAlert = true
                }
            }
            .listStyle(.plain)
            .alert("Delete customer?", isPresented: $showDeleteAlert) {
                Button("Delete", role: .destructive) {
                    if let offsets = pendingDeleteOffsets {
                        for index in offsets {
                            CoreDataHelper.delete(user: customers[index])
                        }
                        pendingDeleteOffsets = nil
                    }
                }
                Button("Cancel", role: .cancel) {
                    pendingDeleteOffsets = nil
                }
            }
            .navigationTitle("Customers")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Logout") {
                        showLogoutAlert = true
                    }
                }
            }
        }
        .alert("Logout?", isPresented: $showLogoutAlert) {
            Button("Logout", role: .destructive) {
                authViewModel.logout()
            }
            Button("Cancel", role: .cancel) { }
        }
    }
}

#Preview {
    AdminHomeView()
        .environmentObject(AuthViewModel())
}
