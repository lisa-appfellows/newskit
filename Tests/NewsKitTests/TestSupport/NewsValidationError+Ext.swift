//
//  NewsValidationError+Ext.swift
//
//
//  Created by Lisa Fellows on 2026-12-14.
//

import Foundation
@testable import NewsKit

extension NewsValidationError {
    static func isMissingRequired(_ error: Error) -> Bool {
        if case .missingRequired = error as? Self {
            return true
        }
        return false
    }

    static func isMissingAtLeastOne(_ error: Error) -> Bool {
        if case .missingAtLeastOne = error as? Self {
            return true
        }
        return false
    }

    static func isInvalidParam(_ error: Error) -> Bool {
        if case .invalidParam = error as? Self {
            return true
        }
        return false
    }

    static func isInvalidCombo(_ error: Error) -> Bool {
        if case .invalidCombo = error as? Self {
            return true
        }
        return false
    }

    static func isParamLimitExceeded(_ error: Error) -> Bool {
        if case .paramLimitExceeded = error as? Self {
            return true
        }
        return false
    }
}
