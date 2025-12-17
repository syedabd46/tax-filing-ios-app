//
//  RegistrationView.swift
//  Assignment4
//
//  Created by Syed on 2025-11-28.
//

import SwiftUI

struct RegistrationView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var phone = ""
    @State private var username = ""
    @State private var street = ""
    @State private var city = ""
    @State private var zipcode = ""
    @State private var company = ""
    
    @State private var showSuccessAlert = false
    @State private var validationError: String?
    
    var canRegister: Bool {
        !name.isEmpty &&
        !email.isEmpty &&
        !password.isEmpty &&
        !phone.isEmpty &&
        !street.isEmpty &&
        !city.isEmpty &&
        !zipcode.isEmpty
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Group {
                    TextField("Full Name", text: $name)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    SecureField("Password", text: $password)
                    TextField("Phone", text: $phone)
                        .keyboardType(.phonePad)
                    TextField("Username (optional)", text: $username)
                    TextField("Street Address", text: $street)
                    TextField("City", text: $city)
                    TextField("Zip/Postal Code", text: $zipcode)
                    TextField("Company (optional)", text: $company)
                }
                .textFieldStyle(.roundedBorder)
                
                if let validationError = validationError {
                    Text(validationError)
                        .foregroundColor(.red)
                }
                
                if !authViewModel.errorMessage.isEmpty {
                    Text(authViewModel.errorMessage)
                        .foregroundColor(.red)
                }
                
                if authViewModel.isLoading {
                    ProgressView()
                }
                
                Button("Register") {
                    validationError = nil
                    authViewModel.errorMessage = ""
                    
                    guard validateForm() else { return }
                    
                    Task {
                        let finalUsername = username.isEmpty ? name.replacingOccurrences(of: " ", with: "").lowercased() : username
                        let finalCompany = company.isEmpty ? "N/A" : company
                        
                        await authViewModel.registerCustomer(
                            name: name,
                            email: email,
                            password: password,
                            phone: phone,
                            username: finalUsername,
                            street: street,
                            city: city,
                            zipcode: zipcode,
                            company: finalCompany
                        )
                        
                        if authViewModel.errorMessage.isEmpty {
                            resetForm()
                            showSuccessAlert = true
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(!canRegister || authViewModel.isLoading)
            }
            .padding()
        }
        .alert("User has been registered successfully!", isPresented: $showSuccessAlert) {
            Button("OK", role: .cancel) { }
        }
    }
    
    private func resetForm() {
        name = ""
        email = ""
        password = ""
        phone = ""
        username = ""
        street = ""
        city = ""
        zipcode = ""
        company = ""
        validationError = nil
        authViewModel.errorMessage = ""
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
        
        if !isValidEmail(email) {
            validationError = "Please enter a valid email address."
            return false
        }
        
        if phone.range(of: "^[0-9]{10}$", options: .regularExpression) == nil {
            validationError = "Phone number must be 10 digits."
            return false
        }
        
        if zipcode.range(of: "^[A-Za-z][0-9][A-Za-z][ -]?[0-9][A-Za-z][0-9]$", options: .regularExpression) == nil {
            validationError = "Please enter a valid postal code (e.g. M1A 1A1)."
            return false
        }
        
        return true
    }
    
    private func isValidEmail(_ value: String) -> Bool {
        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return value.range(of: pattern, options: .regularExpression) != nil
    }
}

#Preview {
    RegistrationView()
        .environmentObject(AuthViewModel())
}
