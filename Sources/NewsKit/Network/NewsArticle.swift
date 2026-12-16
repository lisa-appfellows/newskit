//
//  NewsArticle.swift
//
//
//  Created by Lisa Fellows on 2026-12-15.
//

import Foundation

/// One NewsAPI article, with the nested `source` object flattened.
///
/// Decoding and encoding map `source.id` and `source.name` to ``sourceId`` and
/// ``sourceName``. ``publishedAt`` stays the API's original string; call
/// ``DateSupport/date(from:)`` when you need a `Date`.
public struct NewsArticle: Hashable, Codable {
    /// Source identifier (`source.id`), when NewsAPI provides one.
    public let sourceId: String?

    /// Source display name (`source.name`), when NewsAPI provides one.
    public let sourceName: String?

    /// Byline, when NewsAPI provides one.
    public let author: String?

    /// Article headline.
    public let title: String

    /// Short description, when NewsAPI provides one.
    public let description: String?

    /// Canonical article URL.
    public let url: String

    /// Image URL, when NewsAPI provides one.
    public let urlToImage: String?

    /// Publication timestamp as returned by NewsAPI.
    ///
    /// Stays the original string. Call ``DateSupport/date(from:)`` when you need a `Date`.
    public let publishedAt: String

    /// Article body excerpt, when NewsAPI provides one.
    public let content: String?

    private struct Source: Codable {
        let id: String?
        let name: String?
    }

    private enum CodingKeys: String, CodingKey {
        case source, author, title, `description`
        case url, urlToImage, publishedAt, content
    }

    /// Creates an article from already-flattened fields.
    public init(
        sourceId: String? = nil,
        sourceName: String? = nil,
        author: String? = nil,
        title: String,
        description: String? = nil,
        url: String,
        urlToImage: String? = nil,
        publishedAt: String,
        content: String? = nil
    ) {
        self.sourceId = sourceId
        self.sourceName = sourceName
        self.author = author
        self.title = title
        self.description = description
        self.url = url
        self.urlToImage = urlToImage
        self.publishedAt = publishedAt
        self.content = content
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let source = try container.decodeIfPresent(Source.self, forKey: .source)
        self.sourceId = source?.id
        self.sourceName = source?.name
        self.author = try container.decodeIfPresent(String.self, forKey: .author)
        self.title = try container.decode(String.self, forKey: .title)
        self.description = try container.decodeIfPresent(String.self, forKey: .description)
        self.url = try container.decode(String.self, forKey: .url)
        self.urlToImage = try container.decodeIfPresent(String.self, forKey: .urlToImage)
        self.publishedAt = try container.decode(String.self, forKey: .publishedAt)
        self.content = try container.decodeIfPresent(String.self, forKey: .content)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        let source = Source(id: sourceId, name: sourceName)
        try container.encode(source, forKey: .source)
        try container.encodeIfPresent(author, forKey: .author)
        try container.encode(title, forKey: .title)
        try container.encodeIfPresent(description, forKey: .description)
        try container.encode(url, forKey: .url)
        try container.encodeIfPresent(urlToImage, forKey: .urlToImage)
        try container.encode(publishedAt, forKey: .publishedAt)
        try container.encodeIfPresent(content, forKey: .content)
    }
}
