//
//  NewsArticleTests.swift
//  
//
//  Created by Lisa Fellows on 2026-12-15.
//

import XCTest
@testable import NewsKit

final class NewsArticleTests: XCTestCase {
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    func testLoadedProperties() throws {
        let data = """
        {
            "source": {
                "id": "source.id",
                "name": "Source"
            },
            "author": "Author Name",
            "title": "Article Title",
            "description": "Article description",
            "url": "https://example.com",
            "urlToImage": "https://example.com/image.jpg",
            "publishedAt": "2026-12-06T17:09:25Z",
            "content": "Content"
        }
        """.data(using: .utf8)!

        let decoded = try decoder.decode(NewsArticle.self, from: data)
        XCTAssertEqual(decoded.sourceId, "source.id")
        XCTAssertEqual(decoded.sourceName, "Source")
        XCTAssertEqual(decoded.author, "Author Name")
        XCTAssertEqual(decoded.title, "Article Title")
        XCTAssertEqual(decoded.description, "Article description")
        XCTAssertEqual(decoded.url, "https://example.com")
        XCTAssertEqual(decoded.urlToImage, "https://example.com/image.jpg")
        XCTAssertEqual(decoded.publishedAt, "2026-12-06T17:09:25Z")
        XCTAssertEqual(decoded.content, "Content")
    }

    func testOnlyRequiredProperties() throws {
        let data = """
        {
            "source": null,
            "author": null,
            "title": "Article Title",
            "description": null,
            "url": "https://example.com",
            "urlToImage": null,
            "publishedAt": "2026-12-06T17:09:25Z",
            "content": null
        }
        """.data(using: .utf8)!

        let decoded = try decoder.decode(NewsArticle.self, from: data)
        XCTAssertNil(decoded.sourceName)
        XCTAssertNil(decoded.author)
        XCTAssertEqual(decoded.title, "Article Title")
        XCTAssertNil(decoded.description)
        XCTAssertEqual(decoded.url, "https://example.com")
        XCTAssertNil(decoded.urlToImage)
        XCTAssertEqual(decoded.publishedAt, "2026-12-06T17:09:25Z")
    }

    func testMissingTitleThrowsError() {
        let data = """
        {
            "source": null,
            "author": null,
            "title": null,
            "description": null,
            "url": "https://example.com",
            "urlToImage": null,
            "publishedAt": "2026-12-06T17:09:25Z",
            "content": null
        }
        """.data(using: .utf8)!

        do {
            _ = try decoder.decode(NewsArticle.self, from: data)
            XCTFail("Should have thrown error")
        } catch {
            // good
        }
    }

    func testMissingURLThrowsError() {
        let data = """
        {
            "source": null,
            "author": null,
            "title": "Article title",
            "description": null,
            "url": null,
            "urlToImage": null,
            "publishedAt": "2026-12-06T17:09:25Z",
            "content": null
        }
        """.data(using: .utf8)!

        do {
            _ = try decoder.decode(NewsArticle.self, from: data)
            XCTFail("Should have thrown error")
        } catch {
            // good
        }
    }

    func testMissingPublishedAtThrowsError() {
        let data = """
        {
            "source": null,
            "author": null,
            "title": "Article title",
            "description": null,
            "url": "https://example.com",
            "urlToImage": null,
            "publishedAt": null,
            "content": null
        }
        """.data(using: .utf8)!

        do {
            _ = try decoder.decode(NewsArticle.self, from: data)
            XCTFail("Should have thrown error")
        } catch {
            // good
        }
    }

    func testEncodeToDecodeSucceeds() throws {
        let article = NewsArticle(
            sourceName: "Source",
            author: "Author Name",
            title: "Title",
            description: "Description",
            url: "https://example.com",
            urlToImage: "https://example.com/image.jpg",
            publishedAt: "2026-12-06T17:09:25Z",
            content: "Content"
        )

        let encoded = try encoder.encode(article)
        let decoded = try decoder.decode(NewsArticle.self, from: encoded)
        XCTAssertEqual(article, decoded)
    }
}
