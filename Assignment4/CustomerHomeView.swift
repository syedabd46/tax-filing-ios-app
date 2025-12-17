//
//  CustomerHomeView.swift
//  Assignment4
//
//  Created by Syed on 2025-11-28.
//

import SwiftUI
import MapKit

struct CustomerHomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.managedObjectContext) private var context
    
    @ObservedObject var user: User
    
    @State private var name: String = ""
    @State private var phone: String = ""
    @State private var street: String = ""
    @State private var city: String = ""
    @State private var zipcode: String = ""
    @State private var company: String = ""
    
    @State private var position: MapCameraPosition = .automatic
    @State private var region: MKCoordinateRegion = MKCoordinateRegion()
    
    @State private var showSaveAlert = false
    @State private var showLogoutAlert = false
    @State private var validationError: String?
    
    var canSave: Bool {
        !name.isEmpty && !phone.isEmpty && !street.isEmpty && !city.isEmpty && !zipcode.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Your Details")
                            .font(.headline)
                        
                        TextField("Name", text: $name)
                            .textFieldStyle(.roundedBorder)
                        Text(user.email ?? "")
                            .foregroundColor(.secondary)
                        TextField("Phone", text: $phone)
                            .textFieldStyle(.roundedBorder)
                        TextField("Street", text: $street)
                            .textFieldStyle(.roundedBorder)
                        TextField("City", text: $city)
                            .textFieldStyle(.roundedBorder)
                        TextField("Zip/Postal Code", text: $zipcode)
                            .textFieldStyle(.roundedBorder)
                        TextField("Company", text: $company)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.horizontal)
                    
                    if let validationError = validationError {
                        Text(validationError)
                            .foregroundColor(.red)
                            .padding(.horizontal)
                    }
                    
                    if let statusString = user.status,
                       let status = ProcessStatus(rawValue: statusString) {
                        VStack(spacing: 8) {
                            Text("Process Status")
                                .font(.headline)
                            Text(status.displayName)
                                .padding(8)
                                .frame(maxWidth: .infinity)
                                .background(status.color)
                                .cornerRadius(10)
                        }
                        .padding(.horizontal)
                    }
                    
                    Map(position: $position) {
                        if user.latitude != 0 || user.longitude != 0 {
                            let coord = CLLocationCoordinate2D(latitude: user.latitude, longitude: user.longitude)
                            Marker("Your Location", coordinate: coord)
                        }
                    }
                    .frame(height: 220)
                    .cornerRadius(12)
                    .padding(.horizontal)
                    .onAppear {
                        name = user.name ?? ""
                        phone = formattedPhone(user.phone ?? "")
                        street = user.street ?? ""
                        city = user.city ?? ""
                        zipcode = user.zipcode ?? ""
                        company = user.company ?? ""
                        let coord = CLLocationCoordinate2D(latitude: user.latitude, longitude: user.longitude)
                        region = MKCoordinateRegion(
                            center: coord,
                            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                        )
                        position = .region(region)
                    }
                    .onMapCameraChange { context in
                        region = context.region
                    }
                    
                    Button("Save Changes") {
                        validationError = nil
                        guard validateForm() else { return }
                        showSaveAlert = true
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!canSave)
                    .padding(.horizontal)
                }
            }
            .navigationTitle("My Profile")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Logout") {
                        showLogoutAlert = true
                    }
                }
            }
            .alert("Save changes?", isPresented: $showSaveAlert) {
                Button("Save") {
                    let digits = phoneDigits(from: phone)
                    user.name = name
                    user.phone = digits
                    user.street = street
                    user.city = city
                    user.zipcode = zipcode
                    user.company = company
                    try? context.save()
                    phone = formattedPhone(digits)
                }
                Button("Cancel", role: .cancel) { }
            }
        }
        .alert("Logout?", isPresented: $showLogoutAlert) {
            Button("Logout", role: .destructive) {
                authViewModel.logout()
            }
            Button("Cancel", role: .cancel) { }
        }
    }
    
    private func validateForm() -> Bool {
        if name.range(of: "^[A-Za-z ]+$", options: .regularExpression) == nil {
            validationError = "Name can only contain letters and spaces."
            return false
        }
        
        if city.range(of: "^[A-Za-z ]+$", options: .regularExpression) == nil {
            validationError = "City can only contain letters and spaces."
            return false
        }
        
        let digits = phoneDigits(from: phone)
        if digits.count != 10 {
            validationError = "Phone number must be 10 digits."
            return false
        }
        
        if zipcode.range(of: "^[A-Za-z][0-9][A-Za-z][ -]?[0-9][A-Za-z][0-9]$", options: .regularExpression) == nil {
            validationError = "Please enter a valid postal code (e.g. M1A 1A1)."
            return false
        }
        
        return true
    }
    
    private func phoneDigits(from value: String) -> String {
        value.filter { $0.isNumber }
    }
    
    private func formattedPhone(_ value: String) -> String {
        let digits = value.filter { $0.isNumber }
        if digits.count != 10 { return value }
        let area = digits.prefix(3)
        let prefix = digits.dropFirst(3).prefix(3)
        let line = digits.suffix(4)
        return "\(area)-\(prefix)-\(line)"
    }
}

#Preview {
    CustomerHomeView(user: User())
        .environmentObject(AuthViewModel())
}
