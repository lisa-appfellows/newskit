//
//  NewsAPIErrorTests.swift
//  
//
//  Created by Lisa Fellows on 2026-12-15.
//

import XCTest
@testable import NewsKit

final class NewsAPIErrorTests: XCTestCase {
    func testUnauthorizedStatusCode() throws {
        let unauthorized = try newsError(from: 401)
        XCTAssertEqual(unauthorized.httpStatus, 401)
        XCTAssertEqual(unauthorized.code, "unauthorized")
        XCTAssertFalse(unauthorized.isRetryable)
    }
    
    func testRateLimitedStatusCode() throws {
        let rateLimited = try newsError(from: 429)
        XCTAssertEqual(rateLimited.httpStatus, 429)
        XCTAssertEqual(rateLimited.code, "rateLimited")
        XCTAssertFalse(rateLimited.isRetryable)
    }
    
    func testRetryable4xxErrorStatusCode() throws {
        let retryable = try newsError(from: 408)
        XCTAssertEqual(retryable.httpStatus, 408)
        XCTAssertTrue(retryable.isRetryable)
    }
    
    func testRetryableServerStatusCode() throws {
        try [500, 502, 503, 504].forEach { statusCode in
            let newsError = try newsError(from: statusCode)
            XCTAssertEqual(newsError.httpStatus, statusCode)
            XCTAssertTrue(newsError.isRetryable)
        }
    }
    
    func testNonRetryableServerStatusCode() throws {
        try [501, 505, 511].forEach { statusCode in
            let newsError = try newsError(from: statusCode)
            XCTAssertEqual(newsError.httpStatus, statusCode)
            XCTAssertFalse(newsError.isRetryable)
        }
    }
    
    func test2xxStatusCode() {
        let notError = NewsAPIError.mapStatusCode(200)
        XCTAssertNil(notError)
    }

    func test3xxStatusCode() {
        let notError = NewsAPIError.mapStatusCode(307)
        XCTAssertNil(notError)
    }

    func testOfflineURLError() throws {
        let urlError = URLError(.notConnectedToInternet)
        let newsError = try newsError(from: urlError)
        XCTAssertEqual(newsError, .offline)
        XCTAssertFalse(newsError.isRetryable)
    }

    func testTimedOutURLError() throws {
        let urlError = URLError(.timedOut)
        let newsError = try newsError(from: urlError)
        XCTAssertEqual(newsError.code, "timedOut")
        XCTAssertTrue(newsError.isRetryable)
    }

    func testNetworkLostConnectionURLError() throws {
        let urlError = URLError(.networkConnectionLost)
        let newsError = try newsError(from: urlError)
        XCTAssertEqual(newsError.code, "networkLostConnection")
        XCTAssertTrue(newsError.isRetryable)
    }

    func testUnknownURLError() throws {
        let urlError = URLError(.unknown)
        let newsError = try newsError(from: urlError)
        if case .failedToFetch(let reason) = newsError {
            XCTAssertEqual(reason, urlError.localizedDescription)
            XCTAssertFalse(newsError.isRetryable)
        } else {
            XCTFail("Expected failedToFetch error, found \(newsError.localizedDescription)")
        }
    }

    func testCancelledURLError() throws {
        let urlError = URLError(.cancelled)
        let mapped = NewsAPIError.mapError(urlError)
        XCTAssertNotNil(mapped as? CancellationError)
    }

    func testCancellationError() throws {
        let cancellation = CancellationError()
        let mapped = NewsAPIError.mapError(cancellation)
        XCTAssertNotNil(mapped as? CancellationError)
    }

    func testNewsError() throws {
        let starting = NewsAPIError.invalidResponse
        let returned = try newsError(from: starting)
        XCTAssertEqual(starting, returned)
    }

    func testValidationError() throws {
        let validationError = NewsValidationError.invalidParam(.country)
        let mapped = NewsAPIError.mapError(validationError)
        if case .invalidRequest(let reason) = mapped as? NewsAPIError {
            XCTAssertEqual(reason, validationError.localizedDescription)
        } else {
            XCTFail("Expected invalidRequest, found \(mapped.localizedDescription)")
        }
    }

    private func newsError(from statusCode: Int) throws -> NewsAPIError {
        try XCTUnwrap(NewsAPIError.mapStatusCode(statusCode))
    }

    private func newsError(from error: Error) throws -> NewsAPIError {
        try XCTUnwrap(NewsAPIError.mapError(error) as? NewsAPIError)
    }
}
