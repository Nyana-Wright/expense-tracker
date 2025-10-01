//
//  Expense.swift
//  ExpenseTracker
//
//  Created by Nya Cheng on 9/28/25.
//

import Foundation

struct Expense: Codable, Identifiable {
    let id: UUID
    let amount: Double
    let category: String?
    let description: String?
    let expenseDate: String
    // Convenience initializer: id is optional for callers
    init(id: UUID = UUID(), amount: Double, category: String? = nil, description: String? = nil, expenseDate: String) {
        self.id = id
        self.amount = amount
        self.category = category
        self.description = description
        self.expenseDate = expenseDate
    }
}
