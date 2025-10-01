//
//  APIService.swift
//  ExpenseTracker
//
//  Created by Nya Cheng on 9/28/25.
//

import Foundation

class APIService {
    // If you are running on the Simulator and your server is on your Mac,
    // use localhost. On a physical device, use your Mac's LAN IP.
    #if targetEnvironment(simulator)
    private let baseURL = "http://localhost:8080/api"
    #else
    // Update this to your Mac's current LAN IP when running on device
    private let baseURL = "http://LAN_IP:8080/api"
    #endif

    // Fetch all expenses (no userId required)
    func fetchExpenses(completion: @escaping (Result<[Expense], Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/expenses") else {
            completion(.failure(URLError(.badURL)))
            return
        }

        print("GET \(url.absoluteString)")

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                if let urlError = error as? URLError {
                    print("GET error: \(urlError) (\(urlError.code.rawValue))")
                } else {
                    print("GET error: \(error.localizedDescription)")
                }
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }

            guard let http = response as? HTTPURLResponse else {
                print("GET error: No HTTPURLResponse")
                DispatchQueue.main.async { completion(.failure(URLError(.badServerResponse))) }
                return
            }

            guard (200...299).contains(http.statusCode) else {
                let body = data.flatMap { String(data: $0, encoding: .utf8) } ?? "<no body>"
                print("GET /expenses failed: status=\(http.statusCode) body=\(body)")
                DispatchQueue.main.async { completion(.failure(URLError(.badServerResponse))) }
                return
            }

            guard let data = data else {
                print("GET error: zero-byte data")
                DispatchQueue.main.async { completion(.failure(URLError(.zeroByteResource))) }
                return
            }

            Task { @MainActor in
                do {
                    let expenses = try JSONDecoder().decode([Expense].self, from: data)
                    completion(.success(expenses))
                } catch {
                    print("GET decode error: \(error)")
                    completion(.failure(error))
                }
            }
        }.resume()
    }

    // Create a new expense for a user (backend expects POST /expenses/add/{userId})
    func addExpense(_ expense: Expense, for userId: UUID, completion: @escaping (Result<Expense, Error>) -> Void) {
        let urlString = "\(baseURL)/expenses/add/\(userId)"
        guard let url = URL(string: urlString) else {
            completion(.failure(URLError(.badURL)))
            return
        }

        // Build a payload WITHOUT id so the server treats it as a create
        struct CreateExpensePayload: Encodable {
            let amount: Double
            let category: String?
            let description: String?
            let expenseDate: String
        }
        let payload = CreateExpensePayload(
            amount: expense.amount,
            category: expense.category,
            description: expense.description,
            expenseDate: expense.expenseDate
        )

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            request.httpBody = try JSONEncoder().encode(payload)
        } catch {
            completion(.failure(error))
            return
        }

        print("POST \(url.absoluteString) body=\(String(data: request.httpBody ?? Data(), encoding: .utf8) ?? "<invalid json>")")

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                if let urlError = error as? URLError {
                    print("POST error: \(urlError) (\(urlError.code.rawValue))")
                } else {
                    print("POST error: \(error.localizedDescription)")
                }
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }

            guard let http = response as? HTTPURLResponse else {
                print("POST error: No HTTPURLResponse")
                DispatchQueue.main.async { completion(.failure(URLError(.badServerResponse))) }
                return
            }

            guard (200...299).contains(http.statusCode) else {
                let body = data.flatMap { String(data: $0, encoding: .utf8) } ?? "<no body>"
                print("POST /expenses/add/\(userId) failed: status=\(http.statusCode) body=\(body)")
                DispatchQueue.main.async { completion(.failure(URLError(.badServerResponse))) }
                return
            }

            guard let data = data else {
                print("POST error: zero-byte data")
                DispatchQueue.main.async { completion(.failure(URLError(.zeroByteResource))) }
                return
            }

            Task { @MainActor in
                do {
                    let addedExpense = try JSONDecoder().decode(Expense.self, from: data)
                    completion(.success(addedExpense))
                } catch {
                    print("POST decode error: \(error)")
                    completion(.failure(error))
                }
            }
        }.resume()
    }
}

