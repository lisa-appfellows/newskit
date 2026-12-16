//
//  NewsLimit.swift
//
//
//  Created by Lisa Fellows on 2026-12-14.
//

import Foundation

/// Documented NewsAPI limits for clients to consult.
///
/// Global limits are enforced during validation where applicable.
/// Free-tier limits are informational; plan restrictions surface as API errors.
public enum NewsLimit {
    /// Limits associated with the NewsAPI Developer (free) plan.
    ///
    /// These are not enforced by ``NewsValidation``; use them for UI bounds
    /// or client-side policy. The API returns errors such as
    /// `maximumResultsReached` when exceeded.
    public enum FreeTier {
        /// Approximate searchable history window in days (~one month).
        public static let dayRange = 1...30

        /// Maximum result depth (pagination) on the free plan.
        public static let totalResults = 100
    }

    /// Limits that apply across NewsAPI plans.
    public enum Global {
        /// Maximum number of source identifiers in a single `sources` parameter.
        public static let totalSources = 20

        /// Allowed `pageSize` values; validation clamps into this range.
        public static let pageSizeRange = 1...100
    }
}
