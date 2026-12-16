//
//  DataTransport.swift
//
//
//  Created by Lisa Fellows on 2026-12-15.
//

import Foundation

/// Loads raw bytes and the HTTP response for a request.
public protocol DataTransport {
    /// Performs `request`.
    ///
    /// - Returns: Response body and HTTP metadata.
    /// - Throws: ``NewsAPIError/invalidResponse`` when the response is not HTTP,
    ///   or a transport error from the concrete implementation.
    func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse)
}

/// ``DataTransport`` backed by `URLSession`.
public struct URLSessionTransport: DataTransport {
    private let session: URLSession

    /// Creates a transport that uses `session`.
    ///
    /// - Parameter session: Session that performs requests. Defaults to `.shared`.
    public init(session: URLSession = .shared) {
        self.session = session
    }

    /// Calls `URLSession.data(for:)` and requires an `HTTPURLResponse`.
    public func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NewsAPIError.invalidResponse
        }
        return (data, httpResponse)
    }
}
