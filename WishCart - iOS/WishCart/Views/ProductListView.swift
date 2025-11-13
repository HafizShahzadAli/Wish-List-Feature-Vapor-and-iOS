//
//  ContentView.swift
//  WishCart
//
//  Created by Hafiz Shahzad on 26/10/2025.
//

import SwiftUI

/// Displays a grid of products with navigation to wishlist
struct ProductListView: View {

    // MARK: - Properties
    @StateObject private var viewModel: ProductsViewModel
    @EnvironmentObject private var session: SessionManager
    @State private var gotoWishList: Bool = false

    // Grid layout configuration
    private let gridColumns = [
        GridItem(.flexible(), spacing: 5),
        GridItem(.flexible(), spacing: 5)
    ]

    init(apiService: WishCartAPI = APIService()) {
            _viewModel = StateObject(wrappedValue: ProductsViewModel(apiService: apiService))
        }

    var body: some View {
        NavigationStack {
            ZStack {
                // Product grid scroll view
                ScrollView {
                    LazyVGrid(columns: gridColumns, spacing: 16) {
                        ForEach($viewModel.products) { $product in
                            ProductGridItem(product: $product, onToggleFavourite: {
                                viewModel.toggleFavourite(for: product, userID: session.userID)
                            })
                        }
                    }
                    .padding(.horizontal, 12)
                }
                .navigationTitle("New In")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    // Wishlist button in navigation bar
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            gotoWishList = true
                        } label: {
                            ZStack {
                                Circle()
                                    .stroke(Color.gray, lineWidth: 1)
                                    .frame(width: 35, height: 35)
                                    .overlay {
                                        Image(systemName: "heart")
                                    }
                                    .accessibilityLabel("Go to wishlist")
                            }
                        }
                    }
                }
                // Navigate to wishlist when button tapped
                .navigationDestination(isPresented: $gotoWishList) {
                    WishListView(viewModel: viewModel)
                }

                // Loader during data fetching
                LoadingOverlayView(
                    isLoading: $viewModel.isLoading,
                    errorMessage: $viewModel.errorMessage
                )
            }
        }
        .task {
            await viewModel.loadData(userID: session.userID)
        }
    }
}

#Preview {
    ProductListView()
        .environmentObject(SessionManager(userID: "demo"))
}
