//
//  ExpenseListViewModel.swift
//  ExpenseTracker
//
//  Created by Nya Cheng on 9/28/25.
//

import Foundation
import Combine

final class ExpenseListViewModel: ObservableObject {
    @Published var expenses: [Expense] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let apiService: APIService
    private let userId: UUID

    // IMPORTANT: Replace this with a UUID that exists in your backend DB
    // e.g., the ID of a seeded/test user row.
    private static let defaultBackendUserId = UUID(uuidString: "deb58d99-a6d4-41fe-af37-8e0c0032b35a")!

    // If you later want to go back to per-device IDs, you can restore the
    // loadOrCreateUserId() flow, but for now we always use the backend default.
    init(apiService: APIService = APIService(), userId: UUID? = nil) {
        self.apiService = apiService
        self.userId = userId ?? Self.defaultBackendUserId
    }

    func loadExpenses() {
        isLoading = true
        errorMessage = nil

        apiService.fetchExpenses { [weak self] result in
            guard let self = self else { return }
            self.isLoading = false
            switch result {
            case .success(let expenses):
                self.expenses = expenses
            case .failure(let error):
                self.errorMessage = error.localizedDescription
                self.expenses = []
            }
        }
    }

    // Optional: expose the current userId if needed elsewhere
    var currentUserId: UUID { userId }

    // Add a convenience method to post a new expense and update the list
    func addExpense(amount: Double, category: String?, description: String?, date: Date = Date(), completion: @escaping (Result<Expense, Error>) -> Void = { _ in }) {
        let iso = ISO8601DateFormatter()
        let expense = Expense(
            id: UUID(), // If your server generates the ID, it will be overwritten by the response
            amount: amount,
            category: (category?.isEmpty == true) ? nil : category,
            description: (description?.isEmpty == true) ? nil : description,
            expenseDate: iso.string(from: date)
        )

        apiService.addExpense(expense, for: userId) { [weak self] result in
            switch result {
            case .success(let added):
                self?.expenses.insert(added, at: 0)
                completion(.success(added))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
