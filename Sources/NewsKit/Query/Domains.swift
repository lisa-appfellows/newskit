//
//  Domains.swift
//
//
//  Created by Lisa Fellows on 2026-12-14.
//

import Foundation

/// Article category for `/top-headlines`.
public enum NewsCategory: String, CaseIterable {
    case business
    case entertainment
    case general
    case health
    case science
    case sports
    case technology
}

/// Country code for `/top-headlines`.
///
/// NewsAPI's free Developer plan currently documents `us` as the available option.
public enum NewsCountry: String {
    case us
}

/// Language codes accepted by NewsAPI's `language` parameter (ISO-639-1 style allowlist).
///
/// - Note: NewsAPI uses `ud` for Urdu (nonstandard; ISO is `ur`).
public enum NewsLanguage: String, CaseIterable {
    case ar, de, en, es, fr
    case he, it, nl, no, pt
    case ru, sv, ud, zh

    /// Maps a locale's language code onto NewsAPI's allowlist.
    ///
    /// Special cases: `nb`/`nn` → ``no``, `ur` → ``ud``.
    /// Unsupported codes fall back to ``en``.
    ///
    /// - Parameter locale: Locale whose language code should be mapped. Defaults to `.current`.
    public init(locale: Locale = .current) {
        let code = locale.language.languageCode?.identifier ?? "en"
        switch code {
        case "nn", "nb": self = .no
        case "ur": self = .ud
        default: self = Self(rawValue: code) ?? .en
        }
    }
}

/// Fields that `q` may search within on `/everything` (`searchIn`).
public enum NewsSearchIn: String, CaseIterable {
    case title, description, content
}

/// Sort order for `/everything` (`sortBy`).
public enum NewsSortBy: String, CaseIterable {
    case popularity
    case publishedAt
    case relevancy
}

/// Curated NewsAPI sources with matching domain hosts for defaults.
public enum NewsSource: String, CaseIterable {
    case associatedPress = "associated-press"
    case bbcNews = "bbc-news"
    case cbsNews = "cbs-news"
    case foxNews = "fox-news"
    case nflNews = "nfl-news"
    case techcrunch
    case theVerge = "the-verge"

    /// NewsAPI `sources` identifier.
    public var id: String { rawValue }

    /// Host for NewsAPI `domains` / `excludeDomains`.
    public var domain: String {
        switch self {
        case .associatedPress: return "apnews.com"
        case .bbcNews: return "bbc.co.uk"
        case .cbsNews: return "cbsnews.com"
        case .foxNews: return "foxnews.com"
        case .nflNews: return "nfl.com"
        case .techcrunch: return "techcrunch.com"
        case .theVerge: return "theverge.com"
        }
    }
}
