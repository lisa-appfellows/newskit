//
//  NewsQueryTests.swift
//  
//
//  Created by Lisa Fellows on 2026-12-14.
//

import XCTest
@testable import NewsKit

final class NewsQueryTests: XCTestCase {
    func testEverything_FullParams() {
        let date = Date()
        let query = EverythingQuery(
            search: "search",
            searchIn: [.title],
            from: date,
            to: date,
            language: .en,
            domains: ["domain"],
            excludeDomains: ["excluded"],
            sources: ["source"],
            sortBy: .publishedAt,
            pageSize: 10
        )
        
        let params = query.pathParams
        XCTAssertEqual(
            params,
            [.q("search"),
             .searchIn([.title]),
             .from(date),
             .to(date),
             .language(.en),
             .domains(["domain"]),
             .excludeDomains(["excluded"]),
             .sources(["source"]),
             .sortBy(.publishedAt),
             .pageSize(10)]
        )
    }
    
    func testEverything_OmitsNilValues() {
        let query = EverythingQuery(pageSize: 10)
        let params = query.pathParams
        XCTAssertEqual(params, [.pageSize(10)])
    }

    func testEverything_OmitsEmptySearchValue() {
        let query = EverythingQuery(search: "", pageSize: 10)
        let params = query.pathParams
        XCTAssertEqual(params, [.pageSize(10)])
    }

    func testEverything_OmitsEmptySearchIn() {
        let query = EverythingQuery(searchIn: [], pageSize: 10)
        let params = query.pathParams
        XCTAssertEqual(params, [.pageSize(10)])
    }

    func testEverything_OmitsEmptyDomains() {
        let query = EverythingQuery(domains: [], pageSize: 10)
        let params = query.pathParams
        XCTAssertEqual(params, [.pageSize(10)])
    }

    func testEverything_OmitsEmptyExcludeDomains() {
        let query = EverythingQuery(excludeDomains: [], pageSize: 10)
        let params = query.pathParams
        XCTAssertEqual(params, [.pageSize(10)])
    }

    func testEverything_OmitsEmptySources() {
        let query = EverythingQuery(sources: [], pageSize: 10)
        let params = query.pathParams
        XCTAssertEqual(params, [.pageSize(10)])
    }

    func testEverything_ClampsPageSizeToUpperBoundOnExcess() {
        let query = EverythingQuery(pageSize: 200)
        XCTAssertEqual(query.pageSize, 100)
    }

    func testEverything_ClampsPageSizeToLowerBoundOnDeficit() {
        let query = EverythingQuery(pageSize: 0)
        XCTAssertEqual(query.pageSize, 1)
    }

    func testTopHeadlines_FullSearchParams() {
        let query = TopHeadlinesQuery(search: "search", pageSize: 10)
        let params = query.pathParams
        XCTAssertEqual(params, [.q("search"), .pageSize(10)])
    }

    func testTopHeadlines_FullCountryParams() {
        let query = TopHeadlinesQuery(
            search: "search",
            country: .us,
            category: .business,
            pageSize: 10
        )

        let params = query.pathParams
        XCTAssertEqual(params, [.q("search"), .country(.us), .category(.business), .pageSize(10)])
    }

    func testTopHeadlines_FullSourcesParams() {
        let query = TopHeadlinesQuery(search: "search", sources: ["source"], pageSize: 10)
        let params = query.pathParams
        XCTAssertEqual(params, [.q("search"), .sources(["source"]), .pageSize(10)])
    }

    func testTopHeadlines_OmitsNilSearchValue() {
        let query = TopHeadlinesQuery(search: nil, sources: ["source"], pageSize: 10)

        let params = query.pathParams
        XCTAssertEqual(params, [.sources(["source"]), .pageSize(10)])
    }

    func testTopHeadlines_OmitsEmptySearchValue() {
        let query = TopHeadlinesQuery(search: "", sources: ["source"], pageSize: 10)

        let params = query.pathParams
        XCTAssertEqual(params, [.sources(["source"]), .pageSize(10)])
    }

    func testTopHeadlines_OmitsEmptySources() {
        let query = TopHeadlinesQuery(sources: [], pageSize: 10)
        let params = query.pathParams
        XCTAssertEqual(params, [.pageSize(10)])
    }

    func testTopHeadlines_SearchInit_ClampsPageSizeToUpperBoundOnExcess() {
        let query = TopHeadlinesQuery(search: "search", pageSize: 200)
        XCTAssertEqual(query.pageSize, 100)
    }

    func testTopHeadlines_SourceInit_ClampsPageSizeToUpperBoundOnExcess() {
        let query = TopHeadlinesQuery(sources: [], pageSize: 200)
        XCTAssertEqual(query.pageSize, 100)
    }

    func testTopHeadlines_CountryInit_ClampsPageSizeToUpperBoundOnExcess() {
        let query = TopHeadlinesQuery(country: .us, pageSize: 200)
        XCTAssertEqual(query.pageSize, 100)
    }

    func testTopHeadlines_SearchInit_ClampsPageSizeToLowerBoundOnDeficit() {
        let query = TopHeadlinesQuery(search: "search", pageSize: 0)
        XCTAssertEqual(query.pageSize, 1)
    }

    func testTopHeadlines_SourceInit_ClampsPageSizeToLowerBoundOnDeficit() {
        let query = TopHeadlinesQuery(sources: [], pageSize: 0)
        XCTAssertEqual(query.pageSize, 1)
    }

    func testTopHeadlines_CountryInit_ClampsPageSizeToLowerBoundOnDeficit() {
        let query = TopHeadlinesQuery(country: .us, pageSize: 0)
        XCTAssertEqual(query.pageSize, 1)
    }
}
