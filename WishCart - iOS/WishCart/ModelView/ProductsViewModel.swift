//
//  ProductsViewModel.swift
//  WishCart
//
//  Created by Hafiz Shahzad on 26/10/2025.
//

import Foundation

/// ViewModel to manage products and wishlist state
@MainActor
class ProductsViewModel: ObservableObject {

    // MARK: - Published Properties
    @Published var products: [Product] = []             // All products
    @Published var wishListProducts: [Product] = []     // Favorite products
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let apiService: WishCartAPI

    // MARK: - Initializer
    init(apiService: WishCartAPI = APIService()) {
        self.apiService = apiService
    }

    // MARK: - Load products and wishlist concurrently
    func loadData(userID: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        async let productsResponse = apiService.fetchProducts()
        async let favouriteItems = apiService.fetchFavoriteProducts(userID: userID)

        do {
            let (allProducts, favourites) = try await (productsResponse, favouriteItems)
            let favouriteIDs = Set(favourites.map(\.productID))

            products = allProducts.map { product in
                var updatedProduct = product
                updatedProduct.isFavorite = favouriteIDs.contains(product.productID)
                return updatedProduct
            }

            wishListProducts = products.filter { favouriteIDs.contains($0.productID) }
        } catch {
            handle(error)
        }
    }

    // MARK: - Toggle favorite state
    func toggleFavourite(for product: Product, userID: String) {
        guard let index = products.firstIndex(where: { $0.id == product.id }) else { return }

        errorMessage = nil

        let shouldFavorite = !products[index].isFavorite
        products[index].isFavorite = shouldFavorite
        syncWishlist(with: products[index], isFavorite: shouldFavorite)

        Task {
            do {
                if shouldFavorite {
                    _ = try await apiService.addFavoriteProduct(productID: product.productID, userID: userID)
                } else {
                    try await apiService.removeFavoriteProduct(productID: product.productID, userID: userID)
                }
            } catch {
                await MainActor.run {
                    guard let currentIndex = products.firstIndex(where: { $0.productID == product.productID }) else { return }
                    products[currentIndex].isFavorite.toggle()
                    syncWishlist(with: products[currentIndex], isFavorite: products[currentIndex].isFavorite)
                    handle(error)
                }
            }
        }
    }

    // MARK: - Delete wishlist items
    func deleteWishlistItems(at offsets: IndexSet, userID: String) async {
        let itemsToDelete = offsets.map { wishListProducts[$0] }
        updateCollectionsRemoving(items: itemsToDelete)

        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        for item in itemsToDelete {
            do {
                try await apiService.removeFavoriteProduct(productID: item.productID, userID: userID)
            } catch {
                await MainActor.run {
                    restoreWishlistItem(item)
                    handle(error)
                }
            }
        }
    }

    // MARK: - Private Helpers
    private func syncWishlist(with product: Product, isFavorite: Bool) {
        if isFavorite {
            if let index = wishListProducts.firstIndex(where: { $0.productID == product.productID }) {
                wishListProducts[index] = product
            } else {
                wishListProducts.append(product)
            }
        } else {
            wishListProducts.removeAll { $0.productID == product.productID }
        }
    }

    private func updateCollectionsRemoving(items: [Product]) {
        wishListProducts.removeAll { product in
            items.contains(where: { $0.productID == product.productID })
        }

        for item in items {
            if let index = products.firstIndex(where: { $0.productID == item.productID }) {
                products[index].isFavorite = false
            }
        }
    }

    private func restoreWishlistItem(_ product: Product) {
        if let index = products.firstIndex(where: { $0.productID == product.productID }) {
            products[index].isFavorite = true
            syncWishlist(with: products[index], isFavorite: true)
        } else {
            var restoredProduct = product
            restoredProduct.isFavorite = true
            products.append(restoredProduct)
            syncWishlist(with: restoredProduct, isFavorite: true)
        }
    }

    private func handle(_ error: Error) {
        if let localizedError = error as? LocalizedError, let description = localizedError.errorDescription {
            errorMessage = description
        } else {
            errorMessage = error.localizedDescription
        }
    }
}
