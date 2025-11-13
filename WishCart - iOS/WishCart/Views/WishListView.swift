//
//  WishListView.swift
//  WishCart
//
//  Created by Hafiz Shahzad on 27/10/2025.
//

import SwiftUI

/// Displays the user's wishlist with product images and metadata
struct WishListView: View {
    @ObservedObject var viewModel: ProductsViewModel
    @EnvironmentObject private var session: SessionManager
    
    // Half screen dimensions with safe area consideration
     private var imageWidth: CGFloat {
         (UIScreen.main.bounds.width - 32) / 2 // Accounting for padding
     }
     
     private var imageHeight: CGFloat {
         imageWidth * 1.5 // Maintain 3:4 aspect ratio
     }

    var body: some View {
        ZStack {
            // Main wishlist list
            List {
                ForEach(viewModel.wishListProducts) { item in
                    HStack(alignment: .top, spacing: 16) {
                        // Product image
                        ProductImageView(imageUrl: item.imageUrl)
                            .frame(width: imageWidth , height: imageHeight)
                            .accessibilityHidden(true)

                        // Product details
                        ProductMetaDataView(product: item)
                    }
                 
                }
                .onDelete { indexSet in
                    Task {
                        await viewModel.deleteWishlistItems(at: indexSet, userID: session.userID)
                    }
                }

                if viewModel.wishListProducts.isEmpty {
                    Text("Your wishlist is empty. Please select some items to add to your wishlist.")
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                }
            }
            .listStyle(.plain)
            .background(Color.clear)

            // Overlay shown during loading or error state
            LoadingOverlayView(
                isLoading: $viewModel.isLoading,
                errorMessage: $viewModel.errorMessage
            )
        }
        // Show wishlist count in navigation title
        .navigationTitle("WishList(\(viewModel.wishListProducts.count))")
        .task {
            // Fetch latest wishlist for current user
            await viewModel.loadData(userID: session.userID)
        }
    }
}

// Preview for SwiftUI canvas
#Preview {
    WishListView(viewModel: ProductsViewModel())
        .environmentObject(SessionManager(userID: "demo"))
}
