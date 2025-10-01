//
//  AddExpenseView.swift
//  ExpenseTracker
//
//  Created by Nya Cheng on 9/29/25.
//


import SwiftUI

struct AddExpenseView: View {
    @EnvironmentObject private var viewModel: ExpenseListViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var category: String = ""
    @State private var amount: String = ""
    @State private var description: String = ""
    @State private var errorMessage: String?

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Expense Details")) {
                    TextField("Category", text: $category)
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                    TextField("Description", text: $description)
                }

                if let errorMessage = errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                }

                Button("Add Expense") {
                    submitExpense()
                }
            }
            .navigationTitle("Add Expense")
        }
    }

    private func submitExpense() {
        guard let amountValue = Double(amount) else {
            errorMessage = "Please enter a valid amount."
            return
        }

        viewModel.addExpense(amount: amountValue, category: category, description: description) { result in
            switch result {
            case .success:
                // Clear fields and close
                category = ""
                amount = ""
                description = ""
                errorMessage = nil
                dismiss()
            case .failure(let error):
                errorMessage = "Failed to add expense: \(error.localizedDescription)"
            }
        }
    }
}

struct AddExpenseView_Previews: PreviewProvider {
    static var previews: some View {
        AddExpenseView()
            .environmentObject(ExpenseListViewModel())
    }
}

