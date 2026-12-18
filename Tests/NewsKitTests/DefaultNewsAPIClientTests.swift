//
//  DefaultNewsAPIClientTests.swift
//  
//
//  Created by Lisa Fellows on 2026-12-15.
//

import XCTest
@testable import NewsKit

final class DefaultNewsAPIClientTests: XCTestCase {
    private var retryProbe: RetryProbe!
    override func setUp() {
        super.setUp()
        retryProbe = .init()
    }

    override func tearDown() {
        retryProbe = nil
        super.tearDown()
    }

    func testRequestBuiltCorrectly() async throws {
        let config = NewsAPIConfig(apiKey: "key")
        let result = try makeResult(isErrorResponse: false, statusCode: 200)
        let transport = TransportProbe(results: [result])
        let client = makeClient(config: config, transport: transport)
        let query = makeQuery(search: "search", pageSize: 20)

        let newsPage = try await client.fetch(query, page: 2)
        XCTAssertEqual(newsPage.page, 2)
        XCTAssertEqual(newsPage.totalResults, 20)
        XCTAssertEqual(newsPage.articles.count, 5)
        XCTAssertEqual(retryProbe.lastAttempt, 0)
        XCTAssertEqual(transport.callCount, 1)

        let request = try XCTUnwrap(transport.received)
        let key = request.value(forHTTPHeaderField: config.authHeader)
        XCTAssertEqual(key, config.apiKey)

        let url = try XCTUnwrap(request.url)
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)

        XCTAssertEqual(components?.scheme, "https")
        XCTAssertEqual(components?.host, "newsapi.org")
        XCTAssertEqual(components?.path, "/v2/top-headlines")
        XCTAssertEqual(
            components?.queryItems,
            [.init(name: "q", value: "search"),
             .init(name: "pageSize", value: "20"),
             .init(name: "page", value: "2")]
        )
    }

    func testFetchSucceedsAfterRetryAttempt() async throws {
        let errorResult = FetchOpDataResult.error(URLError(.timedOut))
        let successResult = try makeResult(isErrorResponse: false, statusCode: 200)
        let transport = TransportProbe(results: [errorResult, successResult])
        let client = makeClient(transport: transport)
        let query = makeQuery()

        _ = try await client.fetch(query, page: 1)
        XCTAssertEqual(retryProbe.lastAttempt, 1)
        XCTAssertEqual(transport.callCount, 2)
    }

    func testFetchFailsOnCancellationError() async throws {
        let result = FetchOpDataResult.error(CancellationError())
        let transport = TransportProbe(results: [result])
        let client = makeClient(transport: transport)
        let query = makeQuery()

        do {
            _ = try await client.fetch(query, page: 1)
            XCTFail("Expected to throw")
        } catch is CancellationError {
            XCTAssertEqual(retryProbe.lastAttempt, 0)
            XCTAssertEqual(transport.callCount, 1)
        } catch {
            XCTFail("Expected cancellation error, found \(error.localizedDescription)")
        }
    }
    
    func testBadDataThrowsAPIErrorOnBadStatusCode() async throws {
        let data = Data("not json".utf8)
        let httpResponse = TestSupport.makeHTTPURLResponse(statusCode: 429)
        let result = FetchOpDataResult.success((data, httpResponse))
        let transport = TransportProbe(results: [result])
        let client = makeClient(transport: transport)
        let query = makeQuery()

        do {
            _ = try await client.fetch(query, page: 1)
            XCTFail("Expected to throw")
        } catch {
            let newsError = try XCTUnwrap(error as? NewsAPIError)
            XCTAssertEqual(newsError.httpStatus, 429)
            XCTAssertFalse(newsError.isRetryable)
            XCTAssertEqual(retryProbe.lastAttempt, 0)
            XCTAssertEqual(transport.callCount, 1)
        }
    }

    func testBadDataThrowsDecodingErrorOnGoodStatusCode() async throws {
        let data = Data("not json".utf8)
        let httpResponse = TestSupport.makeHTTPURLResponse(statusCode: 200)
        let result = FetchOpDataResult.success((data, httpResponse))
        let transport = TransportProbe(results: [result])

        let client = makeClient(transport: transport)
        let query = makeQuery()

        do {
            _ = try await client.fetch(query, page: 1)
            XCTFail("Expected to throw")
        } catch {
            if case .decodingFailure = error as? NewsAPIError {
                XCTAssertEqual(retryProbe.lastAttempt, 0)
                XCTAssertEqual(transport.callCount, 1)
            } else {
                XCTFail("Expected decodingFailure, received \(error.localizedDescription)")
            }
        }
    }

    func testBadDataThrowsAfterExhaustedRetriesOnRetryableErrors() async throws {
        let data = Data("not json".utf8)
        let results = Array(repeating: 502, count: 3).map {
            let response = TestSupport.makeHTTPURLResponse(statusCode: $0)
            return FetchOpDataResult.success((data, response))
        }

        let transport = TransportProbe(results: results)
        let client = makeClient(transport: transport)
        let query = makeQuery()

        do {
            _ = try await client.fetch(query, page: 1)
            XCTFail("Expected to throw")
        } catch {
            let newsError = try XCTUnwrap(error as? NewsAPIError)
            XCTAssertEqual(newsError.httpStatus, 502)
            XCTAssertTrue(newsError.isRetryable)
            XCTAssertEqual(retryProbe.lastAttempt, 2)
            XCTAssertEqual(transport.callCount, 3)
        }
    }

    func testErrorNewsResponseThrowsOnValidStatusCode() async throws {
        let result = try makeResult(isErrorResponse: true, statusCode: 200)
        let transport = TransportProbe(results: [result])
        let client = makeClient(transport: transport)
        let query = makeQuery()

        do {
            _ = try await client.fetch(query, page: 1)
            XCTFail("Expected to throw")
        } catch {
            if case .api(let problem) = error as? NewsAPIError {
                XCTAssertEqual(problem.httpStatus, 200)
                XCTAssertEqual(problem.apiStatus, "error")
                XCTAssertEqual(problem.code, "error")
                XCTAssertEqual(problem.message, "Error")
                XCTAssertEqual(retryProbe.lastAttempt, 0)
                XCTAssertEqual(transport.callCount, 1)
            } else {
                XCTFail("Expected api error, found \(error.localizedDescription)")
            }
        }
    }

    func testErrorNewsResponseThrowsOnNonRetryableStatusCode() async throws {
        let result = try makeResult(isErrorResponse: true, statusCode: 429)
        let transport = TransportProbe(results: [result])
        let client = makeClient(transport: transport)
        let query = makeQuery()

        do {
            _ = try await client.fetch(query, page: 1)
            XCTFail("Expected to throw")
        } catch {
            if case .api(let problem) = error as? NewsAPIError {
                XCTAssertEqual(problem.httpStatus, 429)
                XCTAssertEqual(problem.apiStatus, "error")
                XCTAssertEqual(problem.code, "error")
                XCTAssertEqual(problem.message, "Error")
                XCTAssertEqual(retryProbe.lastAttempt, 0)
                XCTAssertEqual(transport.callCount, 1)
            } else {
                XCTFail("Expected api error, found \(error.localizedDescription)")
            }
        }
    }

    func testErrorNewsResponseThrowsAfterExhaustedRetries() async throws {
        let result = try makeResult(isErrorResponse: true, statusCode: 502)
        let results = Array(repeating: result, count: 3)
        let transport = TransportProbe(results: results)
        let client = makeClient(transport: transport)
        let query = makeQuery()

        do {
            _ = try await client.fetch(query, page: 1)
            XCTFail("Expected to throw")
        } catch {
            if case .retryable(let problem) = error as? NewsAPIError {
                XCTAssertEqual(problem.httpStatus, 502)
                XCTAssertEqual(problem.apiStatus, "error")
                XCTAssertEqual(problem.code, "error")
                XCTAssertEqual(problem.message, "Error")
                XCTAssertEqual(retryProbe.lastAttempt, 2)
                XCTAssertEqual(transport.callCount, 3)
            } else {
                XCTFail("Expected retryable error, found \(error.localizedDescription)")
            }
        }
    }

    func testSuccessNewsResponseWithNonOkStatusThrows() async throws {
        let result = try makeResult(isErrorResponse: false, status: "error", statusCode: 200)
        let transport = TransportProbe(results: [result])
        let client = makeClient(transport: transport)
        let query = makeQuery()

        do {
            _ = try await client.fetch(query, page: 1)
            XCTFail("Expected to throw")
        } catch {
            if case .api(let problem) = error as? NewsAPIError {
                XCTAssertEqual(problem.httpStatus, 200)
                XCTAssertEqual(problem.apiStatus, "error")
                XCTAssertNil(problem.code)
                XCTAssertNil(problem.message)
                XCTAssertEqual(retryProbe.lastAttempt, 0)
                XCTAssertEqual(transport.callCount, 1)
            } else {
                XCTFail("Expected api error, found \(error.localizedDescription)")
            }
        }
    }

    func testMissingRequiredParamThrowsInvalidRequest() async throws {
        let result = try makeResult(isErrorResponse: false, statusCode: 200)
        let transport = TransportProbe(results: [result])
        let client = makeClient(transport: transport)
        let query = makeQuery(search: "")

        do {
            _ = try await client.fetch(query, page: 1)
            XCTFail("Expected to throw")
        } catch {
            if case .invalidRequest(let reason) = error as? NewsAPIError {
                XCTAssertTrue(reason.contains("One of the following must be included:"))
                XCTAssertEqual(transport.callCount, 0)
            } else {
                XCTFail("Expected invalidRequest, found \(error.localizedDescription)")
            }
        }
    }

    private func makeQuery(
        search: String = "search",
        pageSize: Int = 10
    ) -> TopHeadlinesQuery {
        .init(search: search, pageSize: pageSize)
    }

    private func makeResult(
        isErrorResponse: Bool,
        status: String? = nil,
        statusCode: Int
    ) throws -> FetchOpDataResult {
        let status = status ?? (isErrorResponse ? "error" : "ok")
        let newsResponse: NewsResponse = isErrorResponse ?
            .init(status: status, code: "error", message: "Error") :
            .init(status: status, totalResults: 20, articles: makeArticles())
        let data = try JSONEncoder().encode(newsResponse)
        let httpResponse = TestSupport.makeHTTPURLResponse(statusCode: statusCode)
        return .success((data, httpResponse))
    }

    private func makeArticles() -> [NewsArticle] {
        TestSupport.makeArticles(in: 1...5)
    }

    private func makeClient(
        config: NewsAPIConfig = NewsAPIConfig(apiKey: "key"),
        transport: TransportProbe
    ) -> DefaultNewsAPIClient {
        .init(config: config, transport: transport, retryClock: retryProbe)
    }
}
