//
//  WishCartApp.swift
//  WishCart
//
//  Created by Hafiz Shahzad on 26/10/2025.
//

import SwiftUI

@main
struct WishCartApp: App {
    // Dummy User as per Case Study
    @StateObject private var session = SessionManager(userID: "user123")

    private let apiConfiguration: APIConfiguration = {
        if let baseURLString = Bundle.main.object(forInfoDictionaryKey: "WishCartAPIBaseURL") as? String,
           let url = URL(string: baseURLString) {
            return APIConfiguration(baseURL: url)
        }
        return APIConfiguration()
    }()

    var body: some Scene {
        WindowGroup {
            ProductListView(
                viewModel: ProductsViewModel(apiService: APIService(configuration: apiConfiguration))
            )
            .environmentObject(session)
        }
    }
}
