//
//  NewsPath.swift
//
//
//  Created by Lisa Fellows on 2026-12-14.
//

import Foundation

/// NewsAPI endpoint path segment and its validation rules.
public enum NewsPath: String {
    /// `/v2/everything` — article search across sources.
    case everything

    /// `/v2/top-headlines` — live top headlines.
    case topHeadlines = "top-headlines"

    /// Validation rules for this endpoint.
    var validation: NewsValidation {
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
