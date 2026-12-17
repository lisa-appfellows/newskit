//
//  NewsQuery.swift
//
//
//  Created by Lisa Fellows on 2026-12-14.
//

import Foundation

/// A NewsAPI request description: endpoint path plus parameters.
///
/// Concrete helpers ``EverythingQuery`` and ``TopHeadlinesQuery`` are provided,
/// but any conformer can supply ``path`` and ``pathParams``. Always call
/// ``validatedParams(forPage:)`` before networking — validation is the API guarantee.
public protocol NewsQuery {
    /// Endpoint this query targets.
    var path: NewsPath { get }

    /// Page size this query is requesting.
    var pageSize: Int { get }

    /// Parameters for the request (may include empties; validation drops them).
    var pathParams: [NewsParam] { get }
}

extension NewsQuery {
    /// Default page size value.
    public var pageSize: Int { 20 }

    /// Validates ``pathParams`` against ``path``'s rules and attaches a page.
    ///
    /// - Parameter page: Requested page number (normalized to at least `1`).
    /// - Returns: Parameters safe to send for this endpoint.
    /// - Throws: ``NewsValidationError`` when the parameter set is invalid.
    public func validatedParams(forPage page: Int) throws -> [NewsParam] {
        try path.validation.validatedParams(pathParams, forPage: page)
    }

    static func clampPageSize(_ current: Int) -> Int {
        let range = NewsLimit.Global.pageSizeRange
        return min(max(range.lowerBound, current), range.upperBound)
    }
}

/// Flexible query builder for `/v2/everything`.
///
/// Most fields are optional. At least one of `search` (`q`), `domains`, or `sources`
/// must be present after empties are dropped — enforced by ``validatedParams(forPage:)``,
/// not by the initializer.
public struct EverythingQuery: NewsQuery {
    /// `/v2/everything`.
    public let path = NewsPath.everything

    /// Keywords for the `q` parameter.
    public let search: String?

    /// Fields to restrict `q` to (`searchIn`).
    public let searchIn: [NewsSearchIn]?

    /// Oldest article timestamp (`from`).
    public let from: Date?

    /// Newest article timestamp (`to`).
    public let to: Date?

    /// Language filter.
    public let language: NewsLanguage?

    /// Domains to include.
    public let domains: [String]?

    /// Domains to exclude.
    public let excludeDomains: [String]?

    /// NewsAPI source identifiers.
    public let sources: [String]?

    /// Sort order.
    public let sortBy: NewsSortBy?

    /// Results per page (`pageSize`), clamped into ``NewsLimit/Global/pageSizeRange``.
    ///
    /// The initializer stores the clamped value. A passed size of `200` is stored as `100`.
    public let pageSize: Int

    /// Query parameters built from the stored fields.
    ///
    /// Empty `search` strings and empty arrays are left out.
    /// ``NewsQuery/validatedParams(forPage:)`` drops any empties that remain and appends `page`.
    public var pathParams: [NewsParam] {
        var params = [NewsParam]()
        if let search, !search.isEmpty { params.append(.q(search)) }
        if let searchIn, !searchIn.isEmpty { params.append(.searchIn(searchIn)) }
        if let from { params.append(.from(from)) }
        if let to { params.append(.to(to)) }
        if let language { params.append(.language(language)) }
        if let domains, !domains.isEmpty {
            params.append(.domains(domains))
        }
        if let excludeDomains, !excludeDomains.isEmpty {
            params.append(.excludeDomains(excludeDomains))
        }
        if let sources, !sources.isEmpty {
            params.append(.sources(sources))
        }
        if let sortBy { params.append(.sortBy(sortBy)) }
        params.append(.pageSize(pageSize))
        return params
    }

    /// Creates an everything query. Call ``NewsQuery/validatedParams(forPage:)`` before use.
    public init(
        search: String? = nil,
        searchIn: [NewsSearchIn]? = nil,
        from: Date? = nil,
        to: Date? = nil,
        language: NewsLanguage? = nil,
        domains: [String]? = nil,
        excludeDomains: [String]? = nil,
        sources: [String]? = nil,
        sortBy: NewsSortBy? = nil,
        pageSize: Int
    ) {
        self.search = search
        self.searchIn = searchIn
        self.from = from
        self.to = to
        self.language = language
        self.domains = domains
        self.excludeDomains = excludeDomains
        self.sources = sources
        self.sortBy = sortBy
        self.pageSize = Self.clampPageSize(pageSize)
    }
}

/// Constrained query builders for `/v2/top-headlines`.
///
/// Initializers encode the legal shapes: search-only, sources (± search),
/// or country (± category, ± search). Do not mix `sources` with `country`/`category`.
/// Still run ``NewsQuery/validatedParams(forPage:)`` so custom conformers and edge
/// cases are checked the same way.
public struct TopHeadlinesQuery: NewsQuery {
    /// `/v2/top-headlines`.
    public let path = NewsPath.topHeadlines

    /// Keywords for the `q` parameter.
    public let search: String?

    /// Country filter (incompatible with `sources`).
    public let country: NewsCountry?

    /// Category filter, incompatible with `sources`.
    ///
    /// The country initializer takes this alongside `country`. Validation also allows
    /// `category` with `q` and without `country`.
    public let category: NewsCategory?

    /// NewsAPI source identifiers (incompatible with `country` / `category`).
    public let sources: [String]?

    /// Results per page (`pageSize`), clamped into ``NewsLimit/Global/pageSizeRange``.
    ///
    /// The initializer stores the clamped value. A passed size of `200` is stored as `100`.
    public let pageSize: Int

    /// Query parameters built from the stored fields.
    ///
    /// Empty `search` strings and empty `sources` are left out.
    /// ``NewsQuery/validatedParams(forPage:)`` drops any empties that remain and appends `page`.
    public var pathParams: [NewsParam] {
        var params = [NewsParam]()
        if let search, !search.isEmpty { params.append(.q(search)) }
        if let country { params.append(.country(country)) }
        if let category { params.append(.category(category)) }
        if let sources, !sources.isEmpty { params.append(.sources(sources)) }
        params.append(.pageSize(pageSize))
        return params
    }

    /// Top headlines filtered by search query only.
    public init(search: String, pageSize: Int) {
        self.search = search
        self.country = nil
        self.category = nil
        self.sources = nil
        self.pageSize = Self.clampPageSize(pageSize)
    }

    /// Top headlines from specific sources, with optional search.
    public init(
        search: String? = nil,
        sources: [String],
        pageSize: Int
    ) {
        self.search = search
        self.country = nil
        self.category = nil
        self.sources = sources
        self.pageSize = Self.clampPageSize(pageSize)
    }

    /// Top headlines for a country, with optional category and search.
    public init(
        search: String? = nil,
        country: NewsCountry,
        category: NewsCategory? = nil,
        pageSize: Int
    ) {
        self.search = search
        self.country = country
        self.category = category
        self.sources = nil
        self.pageSize = Self.clampPageSize(pageSize)
    }
}
