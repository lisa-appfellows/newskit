//
//  NewsAPIConfig.swift
//
//
//  Created by Lisa Fellows on 2026-12-15.
//

import Foundation

/// NewsAPI v2 endpoint settings plus the caller's API key.
///
/// ``baseURL`` and ``authHeader`` are fixed. Only `apiKey` is supplied at init.
public struct NewsAPIConfig {
    /// NewsAPI v2 origin, `https://newsapi.org/v2`.
    public let baseURL = "https://newsapi.org/v2"

    /// Header name used for the API key, `X-Api-Key`.
    public let authHeader = "X-Api-Key"

    /// API key sent on every request.
    public let apiKey: String

    /// Creates a configuration for `apiKey`.
    public init(apiKey: String) {
        self.apiKey = apiKey
    }
}
