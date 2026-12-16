//
//  NewsValidation.swift
//
//
//  Created by Lisa Fellows on 2026-12-14.
//

import Foundation

/// Errors produced when query parameters violate NewsAPI rules for an endpoint.
public enum NewsValidationError: Error, LocalizedError {
    /// One or more required parameters were missing.
    case missingRequired(Set<NewsParam.Name>)

    /// None of the parameters from an “at least one of” set were present.
    case missingAtLeastOne(Set<NewsParam.Name>)

    /// A parameter is not allowed for this endpoint.
    case invalidParam(NewsParam.Name)

    /// A forbidden combination of parameters was present (for example `country` with `sources`).
    case invalidCombo(Set<NewsParam.Name>)

    /// A parameter exceeded a documented API limit (for example too many `sources`).
    case paramLimitExceeded(NewsParam.Name)

    public var errorDescription: String? {
        switch self {
        case .missingRequired(let names):
            return "The following parameters are missing: \(rawNames(names))"
        case .missingAtLeastOne(let names):
            return "One of the following must be included: \(rawNames(names))"
        case .invalidParam(let name):
            return "Invalid parameter: \(name.rawValue)"
        case .invalidCombo(let names):
            return "Invalid Combo: \(rawNames(names))"
        case .paramLimitExceeded(let name):
            return "Parameter limit exceeded: \(name.rawValue)"
        }
    }

    private func rawNames(_ names: Set<NewsParam.Name>) -> String {
        names.map { $0.rawValue }.joined(separator: ",")
    }
}

/// Endpoint-specific rules for validating a parameter list before a request.
///
/// Prefer going through ``NewsQuery/validatedParams(forPage:)`` so any
/// ``NewsQuery`` conformer is checked against its ``NewsPath`` rules.
public struct NewsValidation {
    /// Parameter names that must be present (after empty values are dropped).
    public let required: Set<NewsParam.Name>

    /// Parameter names that must not appear for this endpoint.
    public let forbidden: Set<NewsParam.Name>

    /// At least one of these names must be present.
    public let atLeastOne: Set<NewsParam.Name>

    /// Sets of names that must not appear together.
    public let invalidCombos: [Set<NewsParam.Name>]

    init(
        required: Set<NewsParam.Name> = [],
        forbidden: Set<NewsParam.Name> = [],
        atLeastOne: Set<NewsParam.Name> = [],
        invalidCombos: [Set<NewsParam.Name>] = []
    ) {
        self.required = required
        self.forbidden = forbidden
        self.atLeastOne = atLeastOne
        self.invalidCombos = invalidCombos
    }

    /// Validates and normalizes parameters for a request page.
    ///
    /// - Omits empty values and any inbound ``NewsParam/page(_:)``.
    /// - Clamps ``NewsParam/pageSize(_:)`` into ``NewsLimit/Global/pageSizeRange`` on the returned list. ``EverythingQuery`` and ``TopHeadlinesQuery`` already store a size in that range.
    /// - Throws if `sources` exceeds ``NewsLimit/Global/totalSources``.
    /// - Leaves ``NewsLimit/FreeTier`` to the caller.
    /// - Appends ``NewsParam/page(_:)`` using `max(1, page)`.
    ///
    /// - Parameters:
    ///   - params: Candidate parameters for the request.
    ///   - page: Requested page number (normalized to at least `1`).
    /// - Returns: Parameters ready to encode as query items.
    /// - Throws: ``NewsValidationError`` when rules are violated.
    public func validatedParams(_ params: [NewsParam], forPage page: Int) throws -> [NewsParam] {
        var validated = [NewsParam]()
        var included = Set<NewsParam.Name>()

        for param in params {
            guard !param.value.isEmpty else { continue }
            guard param.name != .page else { continue }

            if forbidden.contains(param.name) {
                throw NewsValidationError.invalidParam(param.name)
            }

            if case .sources(let array) = param,
               array.count > NewsLimit.Global.totalSources {
                throw NewsValidationError.paramLimitExceeded(.sources)
            }

            if case .pageSize(let size) = param,
               !NewsLimit.Global.pageSizeRange.contains(size)
            {
                let range = NewsLimit.Global.pageSizeRange
                let bound = min(max(range.lowerBound, size), range.upperBound)
                validated.append(.pageSize(bound))
                included.insert(param.name)
                continue
            }

            validated.append(param)
            included.insert(param.name)
        }

        if !required.isEmpty, !required.isSubset(of: included) {
            throw NewsValidationError.missingRequired(required)
        }

        if !atLeastOne.isEmpty, included.isDisjoint(with: atLeastOne) {
            throw NewsValidationError.missingAtLeastOne(atLeastOne)
        }

        for combo in invalidCombos where combo.isSubset(of: included) {
            throw NewsValidationError.invalidCombo(combo)
        }

        validated.append(.page(max(1, page)))
        return validated
    }
}
