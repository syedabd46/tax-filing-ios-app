//
//  CoreDataHelper.swift
//  Assignment4
//
//  Created by Syed on 2025-11-28.
//

import CoreData

struct CoreDataHelper {
    static var context: NSManagedObjectContext {
        PersistenceController.shared.container.viewContext
    }
    
    static func seedAdminIfNeeded() {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.predicate = NSPredicate(format: "isAdmin == YES")
        if let count = try? context.count(for: request), count > 0 {
            return
        }
        
        let admin = User(context: context)
        admin.id = UUID()
        admin.name = "Admin User"
        admin.email = "admin@hotmail.com"
        admin.username = "admin"
        admin.phone = "4165019201"
        admin.street = "Head Office"
        admin.city = "Toronto"
        admin.zipcode = "M5V3L9"
        admin.company = "Tax Firm Inc."
        admin.password = "admin123"
        admin.isAdmin = true
        admin.status = ""
        admin.latitude = 0
        admin.longitude = 0
        
        try? context.save()
    }
    
    static func findUser(email: String, password: String) -> User? {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.predicate = NSPredicate(format: "email ==[c] %@ AND password == %@", email, password)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }
    
    static func emailExists(_ email: String) -> Bool {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.predicate = NSPredicate(format: "email ==[c] %@", email)
        if let count = try? context.count(for: request) {
            return count > 0
        }
        return false
    }
    
    static func delete(user: User) {
        context.delete(user)
        try? context.save()
    }
}
