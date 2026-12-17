//
//  NewsPath.swift
//
//
//  Created by Lisa Fellows on 2026-12-14.
//

import Foundation

/// NewsAPI endpoint path segment and its validation rules.
///
/// ``validation`` publishes the rules for ``everything`` and ``topHeadlines``.
/// A query that needs a different rule set builds a ``NewsValidation``.
public enum NewsPath: String {
    /// `/v2/everything` — article search across sources.
    case everything

    /// `/v2/top-headlines` — live top headlines.
    case topHeadlines = "top-headlines"

    /// NewsAPI validation rules for this endpoint.
    ///
    /// ``NewsQuery/validatedParams(forPage:)`` applies this value. Read it when
    /// a custom query should follow the same required, forbidden, and combination
    /// rules. A query with different rules builds a ``NewsValidation`` and calls
    /// ``NewsValidation/validatedParams(_:forPage:)``.
    public var validation: NewsValidation {
        switch self {
        case .everything:
            return .init(
                required: [.pageSize],
                forbidden: [.country, .category],
                atLeastOne: [.q, .domains, .sources]
            )
        case .topHeadlines:
            return .init(
                required: [.pageSize],
                forbidden: [
                    .searchIn,
                    .from,
                    .to,
                    .language,
                    .domains,
                    .excludeDomains,
                    .sortBy
                ],
                atLeastOne: [.q, .country, .sources],
                invalidCombos: [[.category, .sources], [.country, .sources]]
            )
        }
    }
}
