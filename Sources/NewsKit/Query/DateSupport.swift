//
//  DateSupport.swift
//
//
//  Created by Lisa Fellows on 2026-12-14.
//

import Foundation

/// ISO-8601 helpers for NewsAPI date values.
///
/// NewsKit encodes `from` and `to` with ``string(from:)`` as internet date-time
/// (`2026-12-14T23:00:00Z`).
///
/// ``date(from:)`` is for callers. ``NewsArticle/publishedAt`` stays the API's
/// original string; pass that string here when you need a `Date`. Parsing
/// accepts internet date-time, optional fractional seconds, and date-only
/// strings such as `2026-12-14`.
public enum DateSupport {
    /// Full date-time with zone (`yyyy-MM-dd'T'HH:mm:ssXXXXX`).
    private static let dateTimeFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    /// Full date-time with fractional seconds.
    private static let fractionalDateTimeFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    /// Calendar date only (`yyyy-MM-dd`), also accepted by NewsAPI.
    private static let dateOnlyFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withFullDate]
        return f
    }()

    /// Encodes a date as internet date-time for query parameters.
    public static func string(from date: Date) -> String {
        dateTimeFormatter.string(from: date)
    }

    /// Parses a NewsAPI-style ISO-8601 string for the caller.
    ///
    /// Pass ``NewsArticle/publishedAt`` or another NewsAPI date string.
    /// Tries internet date-time, then fractional date-time, then date-only.
    ///
    /// - Parameter string: A NewsAPI date or date-time string.
    /// - Returns: `nil` if none of the supported formats match.
    public static func date(from string: String) -> Date? {
        dateTimeFormatter.date(from: string)
            ?? fractionalDateTimeFormatter.date(from: string)
            ?? dateOnlyFormatter.date(from: string)
    }
}
