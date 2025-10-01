//
//  ExpenseListView.swift
//  ExpenseTracker
//
//  Created by Nya Cheng on 9/28/25.
//

import SwiftUI

struct ExpenseListView: View {
    @StateObject private var viewModel = ExpenseListViewModel()

    var body: some View {
        NavigationView {
            List(viewModel.expenses) { expense in
                VStack(alignment: .leading) {
                    HStack {
                        Text(expense.category ?? "Uncategorized")
                            .font(.headline)
                        Spacer()
                        Text("$\(expense.amount, specifier: "%.2f")")
                            .font(.headline)
                    }
                    Text(expense.description ?? "No description")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(expense.expenseDate)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Expenses")
            .navigationBarItems(
                trailing: NavigationLink(destination: AddExpenseView().environmentObject(viewModel)) {
                    Text("Add")
                }
            )
            .onAppear {
                viewModel.loadExpenses()
            }
        }

    }
}

struct ExpenseListView_Previews: PreviewProvider {
    static var previews: some View {
        ExpenseListView()
    }
}
