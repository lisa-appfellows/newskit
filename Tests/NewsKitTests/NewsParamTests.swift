//
//  NewsParamTests.swift
//  
//
//  Created by Lisa Fellows on 2026-12-14.
//

import XCTest
@testable import NewsKit

final class NewsParamTests: XCTestCase {
    func testSearchIn_ValueString() {
        let param = NewsParam.searchIn([.title, .description, .content])
        XCTAssertEqual(param.value, "title,description,content")
    }

    func testDomains_ValueString() {
        let param = NewsParam.domains(["one", "two", "three"])
        XCTAssertEqual(param.value, "one,two,three")
    }

    func testExcludeDomains_ValueString() {
        let param = NewsParam.excludeDomains(["one", "two", "three"])
        XCTAssertEqual(param.value, "one,two,three")
    }

    func testSources_ValueString() {
        let param = NewsParam.sources(["one", "two", "three"])
        XCTAssertEqual(param.value, "one,two,three")
    }
}
