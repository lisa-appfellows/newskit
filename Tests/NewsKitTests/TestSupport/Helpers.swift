//
//  Helpers.swift
//
//
//  Created by Lisa Fellows on 2026-12-15.
//

import Foundation
@testable import NewsKit

enum FetchOpDataResult { case success((Data, HTTPURLResponse)), error(Error) }

final class RetryProbe: RetryClock {
    var maxRetryAttempts = 2
    var lastAttempt = 0
    func sleepBeforeRetry(for attempt: Int) async throws {
        lastAttempt = attempt
    }
}

final class TransportProbe: DataTransport {
    private var results: [FetchOpDataResult]
    private(set) var received: URLRequest?
    private(set) var callCount = 0

    init(results: [FetchOpDataResult]) {
        self.results = results
    }

    func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        received = request
        callCount += 1

        guard !results.isEmpty else {
            throw NewsAPIError.failedToFetch("Drained results")
        }

        let result = results.removeFirst()
        switch result {
        case .success(let fetchResponse):
            return fetchResponse
        case .error(let error):
            throw error
        }
    }
}
