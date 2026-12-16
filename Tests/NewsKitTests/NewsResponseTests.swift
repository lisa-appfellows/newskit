//
//  NewsResponseTests.swift
//  
//
//  Created by Lisa Fellows on 2026-12-15.
//

import XCTest
@testable import NewsKit

final class NewsResponseTests: XCTestCase {
    private let decoder = JSONDecoder()

    func testArticleResponse() throws {
        let data = """
        {
            "status": "ok",
            "code": null,
            "message": null,
            "totalResults": 50,
            "articles": []
        }
        """.data(using: .utf8)!

        let decoded = try decoder.decode(NewsResponse.self, from: data)
        XCTAssertEqual(decoded.status, "ok")
        XCTAssertNil(decoded.code)
        XCTAssertNil(decoded.message)
        XCTAssertEqual(decoded.totalResults, 50)
        XCTAssertEqual(decoded.articles, [])
    }

    func testErrorResponse() throws {
        let data = """
        {
            "status": "error",
            "code": "unauthorized",
            "message": "Unauthorized",
            "totalResults": null,
            "articles": null
        }
        """.data(using: .utf8)!

        let decoded = try decoder.decode(NewsResponse.self, from: data)
        XCTAssertEqual(decoded.status, "error")
        XCTAssertEqual(decoded.code, "unauthorized")
        XCTAssertEqual(decoded.message, "Unauthorized")
        XCTAssertNil(decoded.totalResults)
        XCTAssertNil(decoded.articles)
    }
}
