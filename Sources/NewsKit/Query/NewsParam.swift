//
//  NewsParam.swift
//
//
//  Created by Lisa Fellows on 2026-12-14.
//

import Foundation

/// A typed NewsAPI query parameter and its wire value.
public enum NewsParam: Equatable {
    case category(NewsCategory)
    case country(NewsCountry)
    case domains([String])
    case excludeDomains([String])
    case from(Date)
    case language(NewsLanguage)
    case page(Int)
    case pageSize(Int)
    case q(String)
    case searchIn([NewsSearchIn])
    case sortBy(NewsSortBy)
    case sources([String])
    case to(Date)

    /// Canonical query-string name for a parameter.
    public enum Name: String {
        case category
        case country
        case domains
        case excludeDomains
        case from
        case language
        case page
        case pageSize
        case q
        case searchIn
        case sortBy
        case sources
        case to
    }

    /// The query-string key for this parameter.
    public var name: Name {
        switch self {
        case .category: return .category
        case .country: return .country
        case .domains: return .domains
        case .excludeDomains: return .excludeDomains
        case .from: return .from
        case .language: return .language
        case .page: return .page
        case .pageSize: return .pageSize
        case .q: return .q
        case .searchIn: return .searchIn
        case .sortBy: return .sortBy
        case .sources: return .sources
        case .to: return .to
        }
    }

    /// String value suitable for a query item.
    ///
    /// Arrays are joined with commas. Dates are encoded with ``DateSupport/string(from:)``.
    /// Empty values are skipped during ``NewsValidation/validatedParams(_:forPage:)``.
    public var value: String {
        switch self {
        case .category(let category):
            return category.rawValue

        case .country(let country):
            return country.rawValue

        case .language(let language):
            return language.rawValue

        case .q(let string):
            return string

        case .searchIn(let searchInArray):
            return searchInArray
                .map { $0.rawValue }
                .joined(separator: ",")

        case .sortBy(let sortBy):
            return sortBy.rawValue

        case .domains(let array),
             .excludeDomains(let array),
             .sources(let array):
            return array.joined(separator: ",")

        case .from(let date), .to(let date):
            return DateSupport.string(from: date)

        case .page(let int), .pageSize(let int):
            return "\(int)"
        }
    }
}
