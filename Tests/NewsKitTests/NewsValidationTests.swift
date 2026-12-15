//
//  NewsValidationTests.swift
//  
//
//  Created by Lisa Fellows on 2026-12-14.
//

import XCTest
@testable import NewsKit

final class NewsValidationTests: XCTestCase {
    func testOmitsEmptyValues() throws {
        let validation = NewsValidation()
        let params: [NewsParam] = [
            .q(""), .domains([]), .excludeDomains([]), .sources([])
        ]
        let validated = try validation.validatedParams(params, forPage: 1)
        XCTAssertEqual(validated, [.page(1)])
    }

    func testOmitsPassedPage() throws {
        let validation = NewsValidation()
        let params = [NewsParam.page(5)]
        let validated = try validation.validatedParams(params, forPage: 2)
        XCTAssertEqual(validated, [.page(2)])
    }

    func testThrowsOnForbidden() {
        let validation = NewsValidation(forbidden: [.category])
        let params = [NewsParam.category(.business)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isInvalidParam(error))
        }
    }

    func testThrowsOnSourcesLimitExceeded() {
        let validation = NewsValidation()
        let sources = Array(1...21).map(String.init)
        let params = [NewsParam.sources(sources)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isParamLimitExceeded(error))
        }
    }

    func testClampsPageSizeToLowerBound() throws {
        let validation = NewsValidation()
        let lower = NewsLimit.Global.pageSizeRange.lowerBound
        let params = [NewsParam.pageSize(lower - 1)]
        let validated = try validation.validatedParams(params, forPage: 1)
        XCTAssertEqual(validated, [.pageSize(lower), .page(1)])
    }

    func testClampsPageSizeToUpperBound() throws {
        let validation = NewsValidation()
        let upper = NewsLimit.Global.pageSizeRange.upperBound
        let params = [NewsParam.pageSize(upper + 1)]
        let validated = try validation.validatedParams(params, forPage: 1)
        XCTAssertEqual(validated, [.pageSize(upper), .page(1)])
    }

    func testLeavesInBoundPageSize() throws {
        let validation = NewsValidation()
        let upper = NewsLimit.Global.pageSizeRange.upperBound
        let withinBounds = upper - 1
        let params = [NewsParam.pageSize(withinBounds)]
        let validated = try validation.validatedParams(params, forPage: 1)
        XCTAssertEqual(validated, [.pageSize(withinBounds), .page(1)])
    }

    func testThrowsOnMissingRequired() throws {
        let validation = NewsValidation(required: [.country])
        let params = [NewsParam.pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isMissingRequired(error))
        }
    }

    func testThrowsOnMissingAtLeastOne() {
        let validation = NewsValidation(atLeastOne: [.country, .sources])
        let params = [NewsParam.pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isMissingAtLeastOne(error))
        }
    }

    func testThrowsOnInvalidCombo() {
        let validation = NewsValidation(invalidCombos: [[.sources, .country]])
        let params = [NewsParam.country(.us), .sources(["source"])]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isInvalidCombo(error))
        }
    }

    func testClampsPageToAtLeastOne() throws {
        let validation = NewsValidation()
        let validated = try validation.validatedParams([], forPage: 0)
        XCTAssertEqual(validated, [.page(1)])
    }
}

// MARK: - Everything
extension NewsValidationTests {
    func testEverything_ThrowsOnForbiddenCountry() {
        let validation = NewsPath.everything.validation
        let params = [NewsParam.country(.us), .pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isInvalidParam(error))
        }
    }

    func testEverything_ThrowsOnForbiddenCategory() {
        let validation = NewsPath.everything.validation
        let params = [NewsParam.category(.business), .pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isInvalidParam(error))
        }
    }

    func testEverything_ThrowsOnMissingRequired() {
        let validation = NewsPath.everything.validation
        let params = [NewsParam.q("search")]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isMissingRequired(error))
        }
    }

    func testEverything_ThrowsOnMissingAtLeastOne() {
        let validation = NewsPath.everything.validation
        let params = [NewsParam.pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isMissingAtLeastOne(error))
        }
    }

    func testEverything_IsValidWithAtLeastSearch() throws {
        let validation = NewsPath.everything.validation
        let params = [NewsParam.q("search"), .pageSize(10)]
        let validated = try validation.validatedParams(params, forPage: 1)
        XCTAssertEqual(validated, [.q("search"), .pageSize(10), .page(1)])
    }

    func testEverything_IsValidWithAtLeastDomains() throws {
        let validation = NewsPath.everything.validation
        let params = [NewsParam.domains(["domain"]), .pageSize(10)]
        let validated = try validation.validatedParams(params, forPage: 1)
        XCTAssertEqual(validated, [.domains(["domain"]), .pageSize(10), .page(1)])
    }

    func testEverything_IsValidWithAtLeastSources() throws {
        let validation = NewsPath.everything.validation
        let params = [NewsParam.sources(["source"]), .pageSize(10)]
        let validated = try validation.validatedParams(params, forPage: 1)
        XCTAssertEqual(validated, [.sources(["source"]), .pageSize(10), .page(1)])
    }
}

// MARK: - TopHeadlines
extension NewsValidationTests {
    func testTopHeadlines_ThrowsOnForbiddenSearchIn() {
        let validation = NewsPath.topHeadlines.validation
        let params = [NewsParam.searchIn([.content]), .pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isInvalidParam(error))
        }
    }

    func testTopHeadlines_ThrowsOnForbiddenFrom() {
        let validation = NewsPath.topHeadlines.validation
        let params = [NewsParam.from(Date()), .pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isInvalidParam(error))
        }
    }

    func testTopHeadlines_ThrowsOnForbiddenTo() {
        let validation = NewsPath.topHeadlines.validation
        let params = [NewsParam.to(Date()), .pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isInvalidParam(error))
        }
    }

    func testTopHeadlines_ThrowsOnForbiddenLanguage() {
        let validation = NewsPath.topHeadlines.validation
        let params = [NewsParam.language(.en), .pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isInvalidParam(error))
        }
    }

    func testTopHeadlines_ThrowsOnForbiddenDomains() {
        let validation = NewsPath.topHeadlines.validation
        let params = [NewsParam.domains(["domain"]), .pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isInvalidParam(error))
        }
    }

    func testTopHeadlines_ThrowsOnForbiddenExcludeDomains() {
        let validation = NewsPath.topHeadlines.validation
        let params = [NewsParam.excludeDomains(["domain"]), .pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isInvalidParam(error))
        }
    }

    func testTopHeadlines_ThrowsOnForbiddenSortBy() {
        let validation = NewsPath.topHeadlines.validation
        let params = [NewsParam.sortBy(.popularity), .pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isInvalidParam(error))
        }
    }

    func testTopHeadlines_ThrowsOnMissingRequired() {
        let validation = NewsPath.topHeadlines.validation
        let params = [NewsParam.q("search")]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isMissingRequired(error))
        }
    }

    func testTopHeadlines_ThrowsOnMissingAtLeastOne() {
        let validation = NewsPath.topHeadlines.validation
        let params = [NewsParam.pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isMissingAtLeastOne(error))
        }
    }

    func testTopHeadlines_IsValidWithAtLeastSearch() throws {
        let validation = NewsPath.topHeadlines.validation
        let params = [NewsParam.q("search"), .pageSize(10)]
        let validated = try validation.validatedParams(params, forPage: 1)
        XCTAssertEqual(validated, [.q("search"), .pageSize(10), .page(1)])
    }

    func testTopHeadlines_IsValidWithAtLeastCountry() throws {
        let validation = NewsPath.topHeadlines.validation
        let params = [NewsParam.country(.us), .pageSize(10)]
        let validated = try validation.validatedParams(params, forPage: 1)
        XCTAssertEqual(validated, [.country(.us), .pageSize(10), .page(1)])
    }

    func testTopHeadlines_IsValidWithAtLeastSources() throws {
        let validation = NewsPath.topHeadlines.validation
        let params = [NewsParam.sources(["source"]), .pageSize(10)]
        let validated = try validation.validatedParams(params, forPage: 1)
        XCTAssertEqual(validated, [.sources(["source"]), .pageSize(10), .page(1)])
    }

    func testTopHeadlines_ThrowsOnInvalidCategorySourceCombo() {
        let validation = NewsPath.topHeadlines.validation
        let params = [NewsParam.category(.business), .sources(["source"]), .pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isInvalidCombo(error))
        }
    }

    func testTopHeadlines_ThrowsOnInvalidCountrySourceCombo() {
        let validation = NewsPath.topHeadlines.validation
        let params = [NewsParam.country(.us), .sources(["source"]), .pageSize(10)]
        XCTAssertThrowsError(try validation.validatedParams(params, forPage: 1)) { error in
            XCTAssertTrue(NewsValidationError.isInvalidCombo(error))
        }
    }
}
