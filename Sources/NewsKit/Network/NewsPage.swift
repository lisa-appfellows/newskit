//
//  NewsPage.swift
//
//
//  Created by Lisa Fellows on 2026-12-15.
//

import Foundation

/// One successful page of articles from ``NewsAPIClient/fetch(_:page:)``.
///
/// Built when the response status is `ok` and the body includes totals and articles.
/// `page` is the page number requested by the client.
public struct NewsPage: Codable {
    /// Total matches NewsAPI reports for the query, across pages.
    public let totalResults: Int

    /// Articles on this page.
    public let articles: [NewsArticle]

    /// Page number passed to ``NewsAPIClient/fetch(_:page:)``.
    public let page: Int
}
