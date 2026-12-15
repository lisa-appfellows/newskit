//
//  DateSupport.swift
//
//
//  Created by Lisa Fellows on 2026-12-14.
//

import Foundation

/// ISO-8601 helpers for NewsAPI date values.
///
/// **Encoding** always uses internet date-time (full date + time + zone),
/// e.g. `2026-12-14T23:00:00Z` — valid for `from` / `to`.
///
/// **Parsing** accepts that form, optional fractional seconds, and date-only
/// strings such as `2026-12-14`.
public enum DateSupport {
    /// Full date-time with zone (`yyyy-MM-dd'T'HH:mm:ssXXXXX`).
    private static let dateTimeFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    /// Full date-time with fractional seconds (some payloads include millis).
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

    /// Parses a NewsAPI-style ISO-8601 string.
    ///
    /// Tries internet date-time, then fractional date-time, then date-only.
    ///
    /// - Returns: `nil` if none of the supported formats match.
    public static func date(from string: String) -> Date? {
        dateTimeFormatter.date(from: string)
            ?? fractionalDateTimeFormatter.date(from: string)
            ?? dateOnlyFormatter.date(from: string)
    }
}
