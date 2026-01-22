//
//  ContentView.swift
//  testAppForAssignment
//
//  Created by Priti Verma on 2026-01-22.
//

import SwiftUI

import SwiftUI

// MARK: - Model (matches the JSON structure)
struct User: Codable, Identifiable {
    let id: Int
    let name: String
    let username: String
    let email: String
    // You can add more fields like address, phone, etc. if needed
}

// MARK: - View Model (handles fetching)
@MainActor
class UserViewModel: ObservableObject {
    @Published var users: [User] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func fetchUsers() async {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/users") else {
            errorMessage = "Invalid URL"
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            
            let decodedUsers = try JSONDecoder().decode([User].self, from: data)
            
            users = decodedUsers
        } catch {
            errorMessage = "Failed to load users: \(error.localizedDescription)"
        }
    }
}

// MARK: - Main View
struct UsersView: View {
    @StateObject private var viewModel = UserViewModel()
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading users…")
                        .scaleEffect(1.4)
                } else if let error = viewModel.errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 60))
                            .foregroundStyle(.red)
                        Text(error)
                            .multilineTextAlignment(.center)
                    }
                    .foregroundStyle(.secondary)
                } else if viewModel.users.isEmpty {
                    Text("No users found")
                        .foregroundStyle(.secondary)
                } else {
                    List(viewModel.users) { user in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(user.name)
                                .font(.headline)
                            Text(user.username)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text(user.email)
                                .font(.caption)
                                .foregroundStyle(.blue)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Users")
            .task {
                // Automatically fetch when view appears
                await viewModel.fetchUsers()
            }
            .refreshable {
                await viewModel.fetchUsers()
            }
        }
    }
}
