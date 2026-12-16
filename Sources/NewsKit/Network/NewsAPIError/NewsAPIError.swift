//
//  NewsAPIError.swift
//
//
//  Created by Lisa Fellows on 2026-12-15.
//

import Foundation

/// Failures produced while building or performing a NewsAPI request.
public enum NewsAPIError: Equatable, Error {
    /// The request URL could not be built.
    case invalidRequest(String)

    /// The transport returned a response that was not HTTP.
    case invalidResponse

    /// The device has no network connection.
    case offline

    /// NewsAPI or HTTP rejected the request. ``isRetryable`` is `false`.
    case api(NewsAPIProblem)

    /// A transient failure ``NewsAPISupport`` may retry.
    case retryable(NewsAPIProblem)

    /// The body could not be decoded, and the HTTP status did not map to an API error.
    case decodingFailure(String)

    /// A transport or unexpected failure. ``isRetryable`` is `false`.
    case failedToFetch(String)

    /// NewsAPI `code` when this error carries a ``NewsAPIProblem``.
    public var code: String? { problem?.code }

    /// HTTP status when this error carries a ``NewsAPIProblem``.
    public var httpStatus: Int? { problem?.httpStatus }

    /// `true` only for ``retryable(_:)``.
    ///
    /// ``NewsAPISupport/fetchNewsPageWithRetry(retryClock:operation:)`` retries while this is `true`.
    public var isRetryable: Bool {
        if case .retryable = self { return true }
        return false
    }

    /// Problem details for ``api(_:)`` and ``retryable(_:)``.
    public var problem: NewsAPIProblem? {
        switch self {
        case .api(let problem),
             .retryable(let problem):
            return problem
        default:
            return nil
        }
    }
}
