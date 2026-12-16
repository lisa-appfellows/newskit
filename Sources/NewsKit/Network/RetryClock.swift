//
//  RetryClock.swift
//
//
//  Created by Lisa Fellows on 2026-12-15.
//

import Foundation

/// Retry budget and wait before another attempt at a failed NewsAPI request.
public protocol RetryClock {
    /// Retries allowed after the first try.
    ///
    /// A value of `2` allows three attempts in total. ``DefaultNewsAPIClient`` reads this
    /// from the clock for each fetch.
    var maxRetryAttempts: Int { get }
    /// Suspends until the next try.
    ///
    /// - Parameter attempt: 1-based retry count. `1` is the first retry after the initial attempt.
    /// - Throws: `CancellationError` when the wait is cancelled.
    func sleepBeforeRetry(for attempt: Int) async throws
}

/// Full-jitter backoff capped at two seconds.
///
/// The delay is a random value in `0...min(2, 0.25 * 2^attempt)` seconds.
/// ``maxRetryAttempts`` defaults to `2` (two retries after the first try).
public struct DefaultRetryClock: RetryClock {
    /// Retries allowed after the first try.
    public var maxRetryAttempts: Int

    /// Creates a clock with the default backoff curve.
    ///
    /// - Parameter maxRetryAttempts: Retries after the first try. Defaults to `2`.
    public init(maxRetryAttempts: Int = 2) {
        self.maxRetryAttempts = maxRetryAttempts
    }

    /// Sleeps for a random delay that grows with `attempt` and stays within two seconds.
    public func sleepBeforeRetry(for attempt: Int) async throws {
        let base = 0.25
        let cap = 2.0
        let attempt = Double(max(0, attempt))
        let ceiling = min(cap, base * pow(2.0, attempt))

        let delay = Double.random(in: 0...ceiling)
        try await Task.sleep(for: .seconds(delay))
    }
}
