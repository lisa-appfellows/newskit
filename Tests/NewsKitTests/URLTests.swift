//
//  URLTests.swift
//  
//
//  Created by Lisa Fellows on 2026-12-16.
//

import XCTest
@testable import NewsKit

final class URLTests: XCTestCase {
    func testHTTPIsValidURL() throws {
        _ = try URL(validString: "http://example.com")
    }

    func testHTTPSIsValidURL() throws {
        _ = try URL(validString: "https://example.com")
    }

    func testMissingSchemeIsNotValidURL() {
        XCTAssertThrowsError(try URL(validString: "example.com")) { error in
            if case .invalidRequest = error as? NewsAPIError {
                // good
            } else {
                XCTFail("Expected invalidRequest, found \(error.localizedDescription)")
            }
        }
    }

    func testMissingDotIsNotValidURL() {
        XCTAssertThrowsError(try URL(validString: "https://examplecom")) { error in
            if case .invalidRequest = error as? NewsAPIError {
                // good
            } else {
                XCTFail("Expected invalidRequest, found \(error.localizedDescription)")
            }
        }
    }
}
