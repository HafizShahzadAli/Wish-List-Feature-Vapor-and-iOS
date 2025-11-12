//
//  ProductMetaDataView.swift
//  WishCart
//
//  Created by Hafiz Shahzad on 27/10/2025.
//

import SwiftUI

/// Displays the product's brand, name, price, and a "NEW" badge
struct ProductMetaDataView: View {
    let product: Product

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Product brand in uppercase
            Text(product.brand.uppercased())
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .accessibilityLabel("Brand \(product.brand)")

            Text(product.name)
                .font(.system(.body, design: .rounded))
                .foregroundColor(.secondary)
                .lineLimit(2)
                .truncationMode(.tail)

            // Product price with currency formatting
            Text("\(product.price.formatted()) AED")
                .font(.system(.footnote, design: .rounded).weight(.semibold))
                .foregroundColor(.secondary)
                .accessibilityLabel("Price \(product.price.formatted()) AED")

            if product.isNewArrival {
                Text("NEW")
                    .font(.system(.caption2, design: .rounded).weight(.bold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(4)
                    .accessibilityLabel("New arrival")
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(.leading, 5)
    }
}

#Preview {
    ProductMetaDataView(product: .sample)
}
