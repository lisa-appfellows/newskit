//
//  TestSupport.swift
//
//
//  Created by Lisa Fellows on 2026-12-15.
//

import Foundation
@testable import NewsKit

enum TestSupport {
    static func makeFetchResponse(statusCode: Int) -> (Data, HTTPURLResponse) {
        return (Data("data".utf8), makeHTTPURLResponse(statusCode: statusCode))
    }

    static func makeHTTPURLResponse(statusCode: Int) -> HTTPURLResponse {
        .init(
            url: URL(string: "https://example.com")!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
    }

    static func makeArticles(in range: ClosedRange<Int>) -> [NewsArticle] {
        Array(range).map { index in
            NewsArticle(
                sourceId: "source.id",
                sourceName: "source",
                author: "Author Name",
                title: "Title \(index)",
                description: "Description",
                url: "https://example.com/\(index)",
                urlToImage: "https://example.com/image.jpg",
                publishedAt: Date().ISO8601Format(),
                content: "Content"
            )
        }
    }

    static func makeNewsPage() -> NewsPage {
        .init(totalResults: 10, articles: makeArticles(in: 1...10), page: 1)
    }
}
