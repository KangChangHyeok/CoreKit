//
//  RRNParserTest.swift
//  CoreKit
//
//  Created by KangChangHyeok on 9/1/25.
//

import XCTest
@testable import CoreKit

final class RRNParserTest: XCTestCase {
    var sut: RRNParser.Type!

    override func setUpWithError() throws {
        try super.setUpWithError()
        sut = RRNParser.self
    }

    override func tearDownWithError() throws {
        try super.tearDownWithError()
        sut = nil
    }

    // MARK: - Helpers
    private func seoulCalendar() -> Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Asia/Seoul") ?? .current
        return cal
    }

    private func expectedAge(year: Int, month: Int, day: Int) -> Int {
        var cal = seoulCalendar()
        let today = Date()
        let comps = cal.dateComponents([.year, .month, .day], from: today)
        var age = (comps.year ?? year) - year
        if let curMonth = comps.month, let curDay = comps.day {
            if curMonth < month || (curMonth == month && curDay < day) {
                age -= 1
            }
        }
        return max(0, age)
    }

    private func expectedKorAge(year: Int) -> Int {
        let cal = seoulCalendar()
        let currentYear = cal.component(.year, from: Date())
        return max(0, (currentYear - year) + 1)
    }

    // MARK: - Validation errors (앞 6자리만 검증)

    // 길이가 6이 아닐 때
    func test_invalidLength() {
        XCTAssertThrowsError(try sut.parse(first: "12345")) { error in
            XCTAssertEqual(error as? RRNParser.Error, .invalidLength)
        }
    }

    // 숫자가 아닌 문자가 포함되었을 때
    func test_nonNumericFirstPart() {
        XCTAssertThrowsError(try sut.parse(first: "97AB15")) { error in
            XCTAssertEqual(error as? RRNParser.Error, .invalidFormat)
        }
    }

    // 존재하지 않는 월 (예: 13월)
    func test_invalidMonth() {
        XCTAssertThrowsError(try sut.parse(first: "971315")) { error in
            XCTAssertEqual(error as? RRNParser.Error, .invalidMonth)
        }
    }

    // 존재하지 않는 일 (예: 2월 30일)
    func test_invalidDay() {
        XCTAssertThrowsError(try sut.parse(first: "970230")) { error in
            XCTAssertEqual(error as? RRNParser.Error, .invalidDay)
        }
    }

    // 윤년(2000년) 2월 29일은 유효
    func test_leapYearValidDay_20000229() throws {
        let info = try sut.parse(first: "000229")
        XCTAssertEqual(info.year, 2000)
        XCTAssertEqual(info.month, 2)
        XCTAssertEqual(info.day, 29)
    }

    // MARK: - 정상 케이스

    // 1900년대(yy > 현재 yy)로 해석되는 경우
    func test_validBirthInfo_1900s() throws {
        let result = try sut.parse(first: "970515")
        XCTAssertEqual(result.year, 1997)
        XCTAssertEqual(result.month, 5)
        XCTAssertEqual(result.day, 15)
        XCTAssertEqual(result.age, expectedAge(year: 1997, month: 5, day: 15))
        XCTAssertEqual(result.korAge, expectedKorAge(year: 1997))
    }

    // 2000년대(yy <= 현재 yy)로 해석되는 경우
    func test_validBirthInfo_2000s() throws {
        let result = try sut.parse(first: "050101")
        XCTAssertEqual(result.year, 2005)
        XCTAssertEqual(result.month, 1)
        XCTAssertEqual(result.day, 1)
        XCTAssertEqual(result.age, expectedAge(year: 2005, month: 1, day: 1))
        XCTAssertEqual(result.korAge, expectedKorAge(year: 2005))
    }

    // 아직 생일이 지나지 않은 해의 만 나이 계산
    func test_ageBeforeBirthdayInThisYear() throws {
        let result = try sut.parse(first: "971215") // 12월 15일, 오늘 시점 이전에 생일이 아직 안 지난 케이스 가정
        XCTAssertEqual(result.year, 1997)
        XCTAssertEqual(result.month, 12)
        XCTAssertEqual(result.day, 15)
        XCTAssertEqual(result.age, expectedAge(year: 1997, month: 12, day: 15))
        XCTAssertEqual(result.korAge, expectedKorAge(year: 1997))
    }

    // 금년 출생: 만 나이는 0, 한국식 나이는 1
    func test_newbornThisYear() throws {
        let result = try sut.parse(first: "250101") // 2025-01-01
        XCTAssertEqual(result.year, 2025)
        XCTAssertEqual(result.month, 1)
        XCTAssertEqual(result.day, 1)
        XCTAssertEqual(result.age, expectedAge(year: 2025, month: 1, day: 1))
        XCTAssertEqual(result.korAge, expectedKorAge(year: 2025))
    }
    
    
    // MARK: - Last Digit Parsing

    func test_lastDigit_invalidLength() {
        XCTAssertThrowsError(try sut.parse(lastDigit: "12")) { error in
            XCTAssertEqual(error as? RRNParser.Error, .invalidLastDigit)
        }
    }

    func test_lastDigit_nonNumeric() {
        XCTAssertThrowsError(try sut.parse(lastDigit: "A")) { error in
            XCTAssertEqual(error as? RRNParser.Error, .invalidLastDigit)
        }
    }

    func test_lastDigit_maleCases() throws {
        XCTAssertEqual(try sut.parse(lastDigit: "1"), .male)
        XCTAssertEqual(try sut.parse(lastDigit: "3"), .male)
    }

    func test_lastDigit_femaleCases() throws {
        XCTAssertEqual(try sut.parse(lastDigit: "2"), .female)
        XCTAssertEqual(try sut.parse(lastDigit: "4"), .female)
    }
}
