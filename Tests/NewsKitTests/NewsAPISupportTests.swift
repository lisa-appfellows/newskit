//
//  NewsAPISupportTests.swift
//  
//
//  Created by Lisa Fellows on 2026-12-15.
//

import XCTest
@testable import NewsKit

final class NewsAPISupportTests: XCTestCase {
    func testValidURL() throws {
        _ = try NewsAPISupport.validURL(from: "https://example.com")
        _ = try NewsAPISupport.validURL(from: "http://example.com")
        assertValidURLThrows("example.com")
        assertValidURLThrows("example")
    }

    func testFetchSucceeds() async throws {
        let probe = RetryProbe()
        let result = makeSuccessResponse()
        let fetchOperator = FetchOperator(
            results: [result],
            shouldFail: false
        )

        try await fetchOperator.fetch(probe: probe)
        XCTAssertEqual(probe.lastAttempt, 0)
        XCTAssertEqual(fetchOperator.callCount, 1)
        XCTAssertNil(fetchOperator.failingError)
    }

    func testFetchFailsAfterTwoRetryAttempts() async throws {
        let probe = RetryProbe()
        let error = NewsAPIError.mapStatusCode(500)!
        let results = Array(repeating: error, count: 3)
            .map { makeErrorResponse($0) }

        let fetchOperator = FetchOperator(results: results, shouldFail: true)

        try await fetchOperator.fetch(probe: probe)
        XCTAssertEqual(probe.lastAttempt, 2)
        XCTAssertEqual(fetchOperator.callCount, 3)

        let failingError = try XCTUnwrap(fetchOperator.failingError as? NewsAPIError)
        XCTAssertEqual(failingError.httpStatus, 500)
    }

    func testFetchSucceedsAfterRetryAttempt() async throws {
        let probe = RetryProbe()
        let results: [TestFetchNewsPageResult] = [
            .error(NewsAPIError.mapStatusCode(502)!),
            makeSuccessResponse()
        ]

        let fetchOperator = FetchOperator(results: results, shouldFail: false)

        try await fetchOperator.fetch(probe: probe)
        XCTAssertEqual(probe.lastAttempt, 1)
        XCTAssertEqual(fetchOperator.callCount, 2)
        XCTAssertNil(fetchOperator.failingError)
    }

    func testFetchFailsAfterNonRetryableError() async throws {
        let probe = RetryProbe()
        let error = NewsAPIError.mapStatusCode(429)!
        let results = [makeErrorResponse(error)]
        let fetchOperator = FetchOperator(results: results, shouldFail: true)

        try await fetchOperator.fetch(probe: probe)
        XCTAssertEqual(probe.lastAttempt, 0)
        XCTAssertEqual(fetchOperator.callCount, 1)

        let failingError = try XCTUnwrap(fetchOperator.failingError as? NewsAPIError)
        XCTAssertEqual(failingError.httpStatus, 429)
    }

    func testFetchFailsAfterCancellationError() async throws {
        let probe = RetryProbe()
        let error = CancellationError()
        let results = [makeErrorResponse(error)]
        let fetchOperator = FetchOperator(results: results, shouldFail: true)

        try await fetchOperator.fetch(probe: probe)
        XCTAssertEqual(probe.lastAttempt, 0)
        XCTAssertEqual(fetchOperator.callCount, 1)

        let failingError = try XCTUnwrap(fetchOperator.failingError)
        XCTAssertNotNil(failingError as? CancellationError )
    }

    private func assertValidURLThrows(_ urlString: String) {
        do {
            _ = try NewsAPISupport.validURL(from: urlString)
            XCTFail("Expected to throw: \(urlString)")
        } catch {
            // good
        }
    }

    private func makeFetchResponse(statusCode: Int) -> (Data, HTTPURLResponse) {
        TestSupport.makeFetchResponse(statusCode: statusCode)
    }

    private func makeSuccessResponse() -> TestFetchNewsPageResult {
        .success(TestSupport.makeNewsPage())
    }

    private func makeErrorResponse(_ error: Error) -> TestFetchNewsPageResult {
        .error(error)
    }
}

// MARK: - FetchOperator
private final class FetchOperator {
    private let results: [TestFetchNewsPageResult]
    private let shouldFail: Bool
    private(set) var callCount = 0
    private(set) var failingError: Error?

    init(results: [TestFetchNewsPageResult], shouldFail: Bool) {
        self.results = results
        self.shouldFail = shouldFail
    }

    func fetch(
        probe: RetryProbe,
        file: StaticString = #file,
        line: UInt = #line
    ) async throws {
        do {
            _ = try await NewsAPISupport.fetchNewsPageWithRetry(
                retryClock: probe,
                operation: {
                    let result = results[callCount]
                    callCount += 1
                    switch result {
                    case .error(let error):
                        throw error
                    case .success(let page):
                        return page
                    }
                }
            )
            if shouldFail { XCTFail("Expected to throw", file: file, line: line) }
        } catch {
            failingError = error
            if !shouldFail { XCTFail("Expected to succeed", file: file, line: line) }
        }
    }
}
