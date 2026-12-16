//
//  NewsAPISupport.swift
//
//
//  Created by Lisa Fellows on 2026-12-15.
//

import Foundation

/// URL checks and the retry loop used by ``DefaultNewsAPIClient``.
public enum NewsAPISupport {
    /// Returns `urlString` when it is an absolute `http` or `https` URL with a dotted host.
    ///
    /// - Throws: ``NewsAPIError/invalidRequest(_:)`` when the string is not a usable URL.
    public static func validURL(from urlString: String) throws -> URL {
        guard let components = URLComponents(string: urlString),
              let scheme = components.scheme?.lowercased(),
              ["http", "https"].contains(scheme),
              let host = components.host,
              !host.isEmpty, host.contains("."),
              let url = URL(string: urlString)
        else {
            throw NewsAPIError.invalidRequest("Could not build URL from string: \(urlString)")
        }
        return url
    }

    /// Runs `operation` and retries while the error is ``NewsAPIError/isRetryable``.
    ///
    /// `maxRetryAttempts` counts retries after the first try. The default `2` allows
    /// three attempts in total. ``RetryClock/sleepBeforeRetry(for:)`` runs between tries.
    /// Errors that are not retryable, including ``CancellationError``, throw immediately.
    ///
    /// - Parameters:
    ///   - retryClock: Delay between retryable failures.
    ///   - maxRetryAttempts: Extra attempts after the initial try. Defaults to `2`.
    ///   - operation: Work that returns a ``NewsPage`` or throws.
    /// - Returns: The first successful page.
    /// - Throws: The last retryable ``NewsAPIError`` once retries are exhausted,
    ///   or the original error when ``NewsAPIError/isRetryable`` is `false`.
    public static func fetchNewsPageWithRetry(
        retryClock: any RetryClock,
        maxRetryAttempts: Int = 2,
        operation: () async throws -> NewsPage
    ) async throws -> NewsPage {
        var attempt = 0

        retryLoop: while attempt <= maxRetryAttempts {
            do {
                return try await operation()
            } catch {
                let retryable = try retryableError(from: error)

                attempt += 1
                if attempt <= maxRetryAttempts {
                    try await retryClock.sleepBeforeRetry(for: attempt)
                } else {
                    throw retryable
                }

                continue retryLoop
            }
        }

        throw NewsAPIError.failedToFetch("Unknown error")
    }

    private static func retryableError(from error: Error) throws -> NewsAPIError  {
        let mappedError = NewsAPIError.mapError(error)

        guard let newsError = mappedError as? NewsAPIError else {
            throw mappedError
        }

        if newsError.isRetryable { return newsError }
        throw newsError
    }
}
