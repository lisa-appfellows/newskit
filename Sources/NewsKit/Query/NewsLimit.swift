//
//  NewsLimit.swift
//
//
//  Created by Lisa Fellows on 2026-12-14.
//

import Foundation

/// Documented NewsAPI limits.
///
/// ``Global/pageSizeRange`` is applied by ``EverythingQuery``, ``TopHeadlinesQuery``,
/// and ``NewsValidation``. ``Global/totalSources`` is applied by ``NewsValidation``.
/// ``FreeTier`` is data for the caller. Validation does not enforce it, and
/// ``NewsAPIClient/fetch(_:page:)`` does not stop when a page would pass
/// ``FreeTier/totalResults``.
public enum NewsLimit {
    /// Free-plan limits for the caller to apply.
    ///
    /// ``NewsValidation`` does not enforce these. NewsAPI returns an error such as
    /// `maximumResultsReached` when a request passes them.
    public enum FreeTier {
        /// Approximate searchable history window in days (~one month).
        ///
        /// Validation leaves this window to NewsAPI.
        public static let dayRange = 1...30

        /// Free-plan result depth. `100`.
        ///
        /// This is separate from ``NewsPage/totalResults``, the match count NewsAPI
        /// reports, which can be larger than this cap. The caller decides when to
        /// stop paging.
        public static let totalResults = 100
    }

    /// Limits that apply across NewsAPI plans.
    public enum Global {
        /// Maximum number of source identifiers in a single `sources` parameter.
        public static let totalSources = 20

        /// Allowed `pageSize` values.
        ///
        /// ``EverythingQuery`` and ``TopHeadlinesQuery`` clamp into this range at init.
        /// ``NewsValidation`` clamps a custom query's request into the same range.
        /// ``NewsPage`` does not include `pageSize`.
        public static let pageSizeRange = 1...100
    }
}
