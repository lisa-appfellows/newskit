//
//  NewsAPIError+Description.swift
//
//
//  Created by Lisa Fellows on 2026-12-15.
//

import Foundation

extension NewsAPIError: LocalizedError {
    /// A single-line description, including ``NewsAPIProblem/description`` when present.
    public var errorDescription: String? {
        switch self {
        case .invalidRequest(let message):
            return "Invalid request: \(message)"
        case .invalidResponse:
            return "Invalid response"
        case .offline:
            return "Offline"
        case .api(let problem):
            return "API Failure: \(problem.description)"
        case .retryable(let problem):
            return "Retryable Failure: \(problem.description)"
        case .decodingFailure(let reason):
            return "Decoding Failure: \(reason)"
        case .failedToFetch(let message):
            return "Failed to fetch: \(message)"
        }
    }
}
