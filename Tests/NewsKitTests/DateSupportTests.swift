//
//  DateSupportTests.swift
//
//
//  Created by Lisa Fellows on 2026-12-14.
//

import XCTest
@testable import NewsKit

final class DateSupportTests: XCTestCase {
    func testStringFromDate_UsesInternetDateTime() {
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = 14
        components.hour = 23
        components.minute = 0
        components.second = 0
        components.timeZone = TimeZone(secondsFromGMT: 0)

        let date = Calendar(identifier: .gregorian).date(from: components)!
        let encoded = DateSupport.string(from: date)

        XCTAssertEqual(encoded, "2026-12-14T23:00:00Z")
    }

    func testDateFromString_ParsesInternetDateTime() {
        let date = DateSupport.date(from: "2026-12-14T23:00:00Z")
        XCTAssertNotNil(date)
        XCTAssertEqual(DateSupport.string(from: date!), "2026-12-14T23:00:00Z")
    }

    func testDateFromString_ParsesFractionalSeconds() {
        let date = DateSupport.date(from: "2026-12-14T23:00:00.123Z")
        XCTAssertNotNil(date)
    }

    func testDateFromString_ParsesDateOnly() {
        let date = DateSupport.date(from: "2026-12-14")
        XCTAssertNotNil(date)

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let components = calendar.dateComponents([.year, .month, .day], from: date!)
        XCTAssertEqual(components.year, 2026)
        XCTAssertEqual(components.month, 12)
        XCTAssertEqual(components.day, 14)
    }

    func testDateFromString_ReturnsNilForInvalid() {
        XCTAssertNil(DateSupport.date(from: "not-a-date"))
    }
}
