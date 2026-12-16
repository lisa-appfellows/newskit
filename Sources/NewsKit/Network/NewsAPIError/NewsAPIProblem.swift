//
//  NewsAPIProblem.swift
//
//
//  Created by Lisa Fellows on 2026-12-15.
//

import Foundation

/// Status and message details for ``NewsAPIError/api(_:)`` and ``NewsAPIError/retryable(_:)``.
public struct NewsAPIProblem: Equatable {
    /// HTTP status code, when the failure came from an HTTP response.
    public let httpStatus: Int?

    /// NewsAPI `status` field, when the body included one.
    public let apiStatus: String?

    /// NewsAPI `code`, or a client-side stand-in such as `timedOut`.
    public let code: String?

    /// NewsAPI `message`, or a short default for the HTTP status.
    public let message: String?

    /// Description for localized error messages.
    public var description: String {
        var string = ""
        if let httpStatus {
            string += "HTTP Status: \(httpStatus)."
            string += " HTTP Localized: \(httpLocalized(httpStatus)). "
        }
        if let apiStatus { string += "API Status: \(apiStatus)." }
        if let code { string += " Code: \(code)." }
        if let message { string += " Message: \(message)." }
        return string
    }

    /// Creates problem details. Omitted fields stay `nil`.
    ///
    /// - Parameters:
    ///   - httpStatus: HTTP status code, when the failure came from an HTTP response.
    ///   - apiStatus: NewsAPI `status` field, when the body included one.
    ///   - code: NewsAPI `code`, or a client-side stand-in such as `timedOut`.
    ///   - message: NewsAPI `message`, or a short default for the HTTP status.
    public init(
        httpStatus: Int? = nil,
        apiStatus: String? = nil,
        code: String? = nil,
        message: String? = nil
    ) {
        self.httpStatus = httpStatus
        self.apiStatus = apiStatus
        self.code = code
        self.message = message
    }

    private func httpLocalized(_ status: Int) -> String {
        HTTPURLResponse.localizedString(forStatusCode: status)
    }
}
