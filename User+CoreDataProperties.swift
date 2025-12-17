//
//  User+CoreDataProperties.swift
//  Assignment4
//
//  Created by Syed on 2025-11-28.
//
//

import Foundation
import CoreData


extension User {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<User> {
        return NSFetchRequest<User>(entityName: "User")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var email: String?
    @NSManaged public var phone: String?
    @NSManaged public var username: String?
    @NSManaged public var street: String?
    @NSManaged public var city: String?
    @NSManaged public var zipcode: String?
    @NSManaged public var company: String?
    @NSManaged public var password: String?
    @NSManaged public var isAdmin: Bool
    @NSManaged public var status: String?
    @NSManaged public var latitude: Double
    @NSManaged public var longitude: Double

}

extension User : Identifiable {

}
