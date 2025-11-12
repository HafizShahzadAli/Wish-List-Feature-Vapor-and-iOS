//
//  ProductGridItem.swift
//  WishCart
//
//  Created by Hafiz Shahzad on 26/10/2025.
//

import SwiftUI

/// Represents a single product item in the grid with image, metadata, and favorite toggle
struct ProductGridItem: View {
    @Binding var product: Product
    @EnvironmentObject private var session: SessionManager
    var viewModel: ProductsViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack(alignment: .topTrailing) {
                // Product image with caching and placeholder
                ProductImageView(imageUrl: product.imageUrl)
                    .aspectRatio(3 / 4, contentMode: .fit)

                // Favorite toggle button
                Button {
                    viewModel.toggleFavourite(for: product, userID: session.userID)
                } label: {
                    Image(systemName: product.isFavorite ? "heart.fill" : "heart")
                        .foregroundColor(.black.opacity(0.7))
                }
                .padding(10)
            }

            // Product details: brand, name, price, badge
            ProductMetaDataView(product: product)
        }
    }
}

// SwiftUI preview
#Preview {
    ProductGridItem(
        product: .constant(.sample),
        viewModel: ProductsViewModel()
    )
    .environmentObject(SessionManager(userID: "demo"))
}
