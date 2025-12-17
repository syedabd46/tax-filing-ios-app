//
//  CustomerDetailView.swift
//  Assignment4
//
//  Created by Syed on 2025-11-28.
//

import SwiftUI
import MapKit

struct CustomerDetailView: View {
    @Environment(\.managedObjectContext) private var context
    
    @ObservedObject var customer: User
    
    @State private var position: MapCameraPosition = .automatic
    @State private var region: MKCoordinateRegion = MKCoordinateRegion()
    @State private var selectedStatus: ProcessStatus = .awaited
    @State private var showSaveAlert = false
    
    var body: some View {
        VStack(spacing: 16) {
            Form {
                Section("Customer Info") {
                    Text(customer.name ?? "")
                    Text(customer.email ?? "")
                    Text(customer.phone ?? "")
                    Text(customer.city ?? "")
                    Text(customer.street ?? "")
                    Text(customer.zipcode ?? "")
                    Text(customer.company ?? "")
                }
                
                Section("Process Status") {
                    Picker("Status", selection: $selectedStatus) {
                        ForEach(ProcessStatus.allCases) { status in
                            Text(status.displayName).tag(status)
                        }
                    }
                    .pickerStyle(.menu)
                    
                    Text(selectedStatus.displayName)
                        .padding(6)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .background(selectedStatus.color)
                        .cornerRadius(8)
                }
                
                Section("Location") {
                    Map(position: $position) {
                        if customer.latitude != 0 || customer.longitude != 0 {
                            let coord = CLLocationCoordinate2D(latitude: customer.latitude, longitude: customer.longitude)
                            Marker(customer.city ?? "", coordinate: coord)
                        }
                    }
                    .frame(height: 220)
                    .onAppear {
                        let coord = CLLocationCoordinate2D(latitude: customer.latitude, longitude: customer.longitude)
                        region = MKCoordinateRegion(
                            center: coord,
                            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                        )
                        position = .region(region)
                        if let statusString = customer.status,
                           let stat = ProcessStatus(rawValue: statusString) {
                            selectedStatus = stat
                        }
                    }
                    .onMapCameraChange { context in
                        region = context.region
                    }
                }
            }
            
            Button("Save Status") {
                showSaveAlert = true
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal)
        }
        .navigationTitle(customer.name ?? "Customer")
        .alert("Save changes?", isPresented: $showSaveAlert) {
            Button("Save", role: .none) {
                customer.status = selectedStatus.rawValue
                try? context.save()
            }
            Button("Cancel", role: .cancel) { }
        }
    }
}

#Preview {
    CustomerDetailView(customer: User())
}
