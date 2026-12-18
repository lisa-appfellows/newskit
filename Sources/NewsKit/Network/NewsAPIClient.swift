//
//  NewsAPIClient.swift
//
//
//  Created by Lisa Fellows on 2026-12-15.
//

import Foundation

/// Fetches a validated NewsAPI query and returns one page of articles.
public protocol NewsAPIClient {
    /// Loads a single page for `query`.
    ///
    /// Callers can rely on ``NewsQuery/validatedParams(forPage:)`` running before the request.
    /// ``NewsPage/totalResults`` is the match count NewsAPI reports. This method does not
    /// compare it with ``NewsLimit/FreeTier/totalResults`` or decide that paging should stop.
    ///
    /// - Parameters:
    ///   - query: Endpoint and parameters to send.
    ///   - page: Requested page number. Validation raises values below `1` to `1`.
    /// - Returns: A successful page of articles.
    /// - Throws: ``NewsAPIError/invalidRequest(_:)`` when the query is illegal, or another
    ///   ``NewsAPIError`` when the request fails. `CancellationError` propagates as cancellation.
    func fetch(_ query: any NewsQuery, page: Int) async throws -> NewsPage
}

/// NewsAPI client that validates a query, sends it, and retries transient failures.
///
/// Requests are `GET` against ``NewsAPIConfig/baseURL``, with the API key in
/// ``NewsAPIConfig/authHeader``. A ``NewsPage`` is returned when the body status is
/// `ok` and includes `totalResults` and `articles`. This client retries
/// ``NewsAPIError/retryable(_:)`` failures. The retry budget is
/// ``RetryClock/maxRetryAttempts``.
public final class DefaultNewsAPIClient: NewsAPIClient {
    private let config: NewsAPIConfig
    private let transport: any DataTransport
    private let retryClock: any RetryClock

    /// Creates a client from explicit transport, configuration, and retry policy.
    ///
    /// - Parameters:
    ///   - transport: Performs the HTTP request.
    ///   - config: Base URL and API key.
    ///   - retryClock: Retry budget and delay between retryable attempts.
    public init(
        config: NewsAPIConfig,
        transport: any DataTransport,
        retryClock: any RetryClock
    ) {
        self.transport = transport
        self.config = config
        self.retryClock = retryClock
    }

    /// Creates a client that sends with `session` and retries with `retryClock`.
    ///
    /// - Parameters:
    ///   - config: Base URL and API key.
    ///   - session: Session used by ``URLSessionTransport``. Defaults to `.shared`.
    ///   - retryClock: Retry budget and delay between retryable attempts. Defaults to ``DefaultRetryClock``.
    public init(
        config: NewsAPIConfig,
        session: URLSession = .shared,
        retryClock: any RetryClock = DefaultRetryClock()
    ) {
        self.config = config
        self.transport = URLSessionTransport(session: session)
        self.retryClock = retryClock
    }

    /// Validates `query` for `page`, sends the request, and decodes a ``NewsPage``.
    ///
    /// ``NewsQuery/validatedParams(forPage:)`` raises `page` values below `1` to `1`
    /// and clamps `pageSize` into ``NewsLimit/Global/pageSizeRange``.
    /// ``EverythingQuery`` and ``TopHeadlinesQuery`` already store that clamped size.
    /// This method returns one page. It does not stop when ``NewsPage/totalResults``
    /// or ``NewsLimit/FreeTier/totalResults`` is reached.
    /// Decode failures adopt ``NewsAPIError/mapStatusCode(_:apiStatus:code:message:)``
    /// when the HTTP status is a failure. A success status that still fails to decode
    /// surfaces as ``NewsAPIError/decodingFailure(_:)``.
    ///
    /// - Throws: ``NewsAPIError/invalidRequest(_:)`` when the query is illegal, or another
    ///   ``NewsAPIError`` when the URL, transport, status, or payload fails. `CancellationError` propagates as cancellation.
    public func fetch(_ query: any NewsQuery, page: Int) async throws -> NewsPage {
        let url = try URL(validString: config.baseURL)

        let queryItems = try queryItems(from: query, page: page)

        let loadedURL = url
            .appending(path: query.path.rawValue)
            .appending(queryItems: queryItems)

        var request = URLRequest(url: loadedURL)
        request.httpMethod = "GET"
        request.setValue(config.apiKey, forHTTPHeaderField: config.authHeader)

        return try await fetchWithRetry(request: request, page: page)
    }

    private func queryItems(from query: any NewsQuery, page: Int) throws -> [URLQueryItem] {
        do {
            return try query.validatedParams(forPage: page)
                .map { URLQueryItem(name: $0.name.rawValue, value: $0.value) }
        } catch {
            throw NewsAPIError.mapError(error)
        }
    }

    private func fetchWithRetry(request: URLRequest, page: Int) async throws -> NewsPage {
        let clock = retryClock
        let maxRetries = max(0, clock.maxRetryAttempts)
        var attempt = 0

        while true {
            do {
                return try await fetch(request, page: page)
            } catch {
                let mappedError = NewsAPIError.mapError(error)

                guard let newsError = mappedError as? NewsAPIError else {
                    throw mappedError
                }

                guard newsError.isRetryable, attempt < maxRetries else {
                    throw newsError
                }
                
                attempt += 1
                try await clock.sleepBeforeRetry(for: attempt)
            }
        }
    }

    private func fetch(_ request: URLRequest, page: Int) async throws -> NewsPage {
        let (data, httpResponse) = try await transport.data(for: request)
        let statusCode = httpResponse.statusCode
        let newsResponse = try decode(data, statusCode: statusCode)
        return try newsPage(
            from: newsResponse,
            page: page,
            statusCode: statusCode
        )
    }

    private func decode(_ data: Data, statusCode: Int) throws -> NewsResponse {
        do {
            return try JSONDecoder().decode(NewsResponse.self, from: data)
        } catch {
            let message = error.localizedDescription
            if let statusError = NewsAPIError.mapStatusCode(statusCode, message: message) {
                throw statusError
            }
            throw NewsAPIError.decodingFailure(message)
        }
    }

    private func newsPage(
        from newsResponse: NewsResponse,
        page: Int,
        statusCode: Int
    ) throws -> NewsPage {
        guard newsResponse.status == "ok",
              let totalResults = newsResponse.totalResults,
              let articles = newsResponse.articles
        else {
            if let statusError = NewsAPIError.mapStatusCode(
                statusCode,
                apiStatus: newsResponse.status,
                code: newsResponse.code,
                message: newsResponse.message
            ) {
                throw statusError
            }

            throw NewsAPIError.api(NewsAPIProblem(
                httpStatus: statusCode,
                apiStatus: newsResponse.status,
                code: newsResponse.code,
                message: newsResponse.message
            ))
        }

        return NewsPage(
            totalResults: totalResults,
            articles: articles,
            page: page
        )
    }
}
