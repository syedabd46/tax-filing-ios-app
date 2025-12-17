//
//  AuthViewModel.swift
//  Assignment4
//
//  Created by Syed on 2025-11-28.
//

import Foundation
import Combine
import CoreLocation
import CoreData

class AuthViewModel: ObservableObject {
    @Published var currentUser: User?
    @Published var errorMessage: String = ""
    @Published var isLoading: Bool = false
    
    private let geocoder = CLGeocoder()
    
    func login(email: String, password: String) {
        errorMessage = ""
        if let user = CoreDataHelper.findUser(email: email, password: password) {
            currentUser = user
        } else {
            errorMessage = "Invalid credentials"
        }
    }
    
    func logout() {
        currentUser = nil
    }
    
    func registerCustomer(name: String,
                          email: String,
                          password: String,
                          phone: String,
                          username: String,
                          street: String,
                          city: String,
                          zipcode: String,
                          company: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = ""
        }
        
        if CoreDataHelper.emailExists(email) {
            await MainActor.run {
                isLoading = false
                errorMessage = "Email already registered"
            }
            return
        }
        
        let addressString = "\(street), \(city), \(zipcode)"
        
        var coordinate = CLLocationCoordinate2D(latitude: 0, longitude: 0)
        do {
            let placemarks = try await geocoder.geocodeAddressString(addressString)
            if let location = placemarks.first?.location {
                coordinate = location.coordinate
            }
        } catch {
        }
        
        let context = CoreDataHelper.context
        let user = User(context: context)
        user.id = UUID()
        user.name = name
        user.email = email
        user.password = password
        user.phone = phone
        user.username = username
        user.street = street
        user.city = city
        user.zipcode = zipcode
        user.company = company
        user.isAdmin = false
        user.status = ProcessStatus.awaited.rawValue
        user.latitude = coordinate.latitude
        user.longitude = coordinate.longitude
        
        do {
            try context.save()
            await MainActor.run {
                isLoading = false
            }
        } catch {
            await MainActor.run {
                isLoading = false
                errorMessage = "Failed to save user"
            }
        }
    }
}
