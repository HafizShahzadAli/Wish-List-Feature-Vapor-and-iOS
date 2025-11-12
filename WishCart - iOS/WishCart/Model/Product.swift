//
//  Product.swift
//  WishCart
//
//  Created by Hafiz Shahzad on 26/10/2025.
//

import Foundation

/// Represents a product in the catalog
struct Product: Codable, Identifiable {
    var id = UUID()              // Local ID for SwiftUI views
    var productID: String        // Backend product ID
    var category: String
    var brand: String
    var imageUrl: String
    var addDate: String
    var price: Double
    var name: String
    var isFavorite: Bool = false // Track if product is marked as favorite

    // Map backend keys to Swift property names
    enum CodingKeys: String, CodingKey {
        case productID = "_id"
        case category
        case brand
        case imageUrl
        case addDate
        case price
        case name
    }

    /// Attempts to convert the `addDate` string into a `Date` value using ISO 8601 parsing.
    var addedOn: Date? {
        if let date = Product.isoDateFormatter.date(from: addDate) {
            return date
        }
        return Product.isoDateFormatterWithFractionalSeconds.date(from: addDate)
    }

    /// Indicates whether the product qualifies as a "new arrival" within the last week.
    var isNewArrival: Bool {
        guard let addedOn else { return false }
        return addedOn.isWithinLastWeek()
    }

    // Sample product for previews or testing
    static let sample = Product(
        productID: "1234",
        category: "shoes",
        brand: "Prada",
        imageUrl: "https://static.vecteezy.com/system/resources/previews/027/252/617/non_2x/modern-sport-shoes-free-png.png",
        addDate: "2025-10-22T10:15:30Z",
        price: 2860,
        name: "Triple S Paint Sneaker"
    )
}

private extension Product {
    static let isoDateFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    static let isoDateFormatterWithFractionalSeconds: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()
}
