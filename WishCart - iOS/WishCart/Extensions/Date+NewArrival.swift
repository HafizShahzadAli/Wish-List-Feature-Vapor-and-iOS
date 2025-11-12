//
//  Date+NewArrival.swift
//  WishCart
//
//  Created by Hafiz Shahzad on 26/10/2025.
//

import Foundation

extension Date {
    /// Returns `true` when the date falls within the last seven days relative to the provided reference date.
    /// Defaults to comparing with `Date.now` so it can be used directly from the UI layer.
    func isWithinLastWeek(relativeTo referenceDate: Date = .now) -> Bool {
        guard let dayDifference = Calendar.current.dateComponents([.day], from: self, to: referenceDate).day else {
            return false
        }
        return (0...7).contains(dayDifference)
    }
}
