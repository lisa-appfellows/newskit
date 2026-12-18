//
//  NewsAPIError+Mapping.swift
//
//
//  Created by Lisa Fellows on 2026-12-15.
//

import Foundation

extension NewsAPIError {
    /// Maps an HTTP status to an API error, or returns `nil` when the status is a success or unrecognized.
    ///
    /// - Parameters:
    ///   - statusCode: HTTP status from the response.
    ///   - apiStatus: NewsAPI `status` field, when the body included one.
    ///   - code: NewsAPI `code`, when the body included one.
    ///   - message: NewsAPI `message`, when the body included one.
    /// - Returns: A ``NewsAPIError`` for a recognized failure status, or `nil`.
    public static func mapStatusCode(
        _ statusCode: Int,
        apiStatus: String? = nil,
        code: String? = nil,
        message: String? = nil
    ) -> NewsAPIError? {
        if (200..<400).contains(statusCode) { return nil }

        let defaultCode: String?
        let defaultMessage: String?
        let isRetryable: Bool

        switch statusCode {
        case 401:
            defaultCode = "unauthorized"
            defaultMessage = "Unauthorized"
            isRetryable = false
        case 429:
            defaultCode = "rateLimited"
            defaultMessage = "Rate Limited"
            isRetryable = false
        case 408:
            defaultCode = "requestTimeout"
            defaultMessage = "Request Timeout"
            isRetryable = true
        case 400..<500:
            defaultCode = "badRequest"
            defaultMessage = "Bad Request"
            isRetryable = false
        case 500, 502, 503, 504:
            defaultCode = "serverError"
            defaultMessage = "Server Error"
            isRetryable = true
        case 500..<600:
            defaultCode = "serverError"
            defaultMessage = "Server Error"
            isRetryable = false
        default: return nil
        }

        let problem = NewsAPIProblem(
            httpStatus: statusCode,
            apiStatus: apiStatus,
            code: code ?? defaultCode,
            message: message ?? defaultMessage
        )

        return isRetryable ? .retryable(problem) : .api(problem)
    }

    /// Converts a thrown error into a ``NewsAPIError``, preserving cancellation.
    ///
    /// ``NewsAPIError`` values pass through. ``NewsValidationError`` becomes
    /// ``invalidRequest(_:)`` with the validation message. `URLError.notConnectedToInternet` becomes
    /// ``offline``. `URLError.timedOut` and `URLError.networkConnectionLost` become
    /// ``retryable(_:)``. `CancellationError` and `URLError.cancelled` stay
    /// `CancellationError`. Any other error becomes ``failedToFetch(_:)``.
    public static func mapError(_ error: Error) -> Error {
        switch error {
        case is CancellationError:
            return CancellationError()
        case let validationError as NewsValidationError:
            return NewsAPIError.invalidRequest(validationError.localizedDescription)
        case let newsError as NewsAPIError:
            return newsError
        case let urlError as URLError:
            return mapURLError(urlError)
        default:
            return NewsAPIError.failedToFetch(error.localizedDescription)
        }
    }

    private static func mapURLError(_ urlError: URLError) -> Error {
        switch urlError.code {
        case .cancelled:
            return CancellationError()

        case .notConnectedToInternet:
            return NewsAPIError.offline

        case .timedOut:
            let problem = NewsAPIProblem(
                code: "timedOut",
                message: urlError.localizedDescription
            )
            return NewsAPIError.retryable(problem)

        case .networkConnectionLost:
            let problem = NewsAPIProblem(
                code: "networkLostConnection",
                message: urlError.localizedDescription
            )
            return NewsAPIError.retryable(problem)

        default:
            return NewsAPIError.failedToFetch(urlError.localizedDescription)
        }
    }
}
