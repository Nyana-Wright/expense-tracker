//
//  User.swift
//  ExpenseTracker
//
//  Created by Nya Cheng on 9/28/25.
//

import Foundation

struct User: Codable, Identifiable {
    let id: UUID
    let email: String
    let password: String
    init(id: UUID = UUID(), email: String, password: String) {
        self.id = id
        self.email = email
        self.password = password
    }
}
