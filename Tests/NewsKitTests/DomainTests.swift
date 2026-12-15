//
//  DomainTests.swift
//  
//
//  Created by Lisa Fellows on 2026-12-14.
//

import XCTest
@testable import NewsKit

final class DomainTests: XCTestCase {
    func testNewsLanguageLocaleMappingOnExceptions() {
        let urLocale = Locale(identifier: "ur")
        XCTAssertEqual(NewsLanguage(locale: urLocale), .ud)

        let nnLocale = Locale(identifier: "nn")
        XCTAssertEqual(NewsLanguage(locale: nnLocale), .no)

        let nbLocale = Locale(identifier: "nb")
        XCTAssertEqual(NewsLanguage(locale: nbLocale), .no)

        let unknown = Locale(identifier: "bbbb")
        XCTAssertEqual(NewsLanguage(locale: unknown), .en)
    }
}
