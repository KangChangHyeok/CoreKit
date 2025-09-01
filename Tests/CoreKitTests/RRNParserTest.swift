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
    
    // 길이가 6이 아닐 때
    func test_invalidLength() {
        XCTAssertThrowsError(try sut.parse(first: "12345", lastDigit: "1")) { error in
            XCTAssertEqual(error as? RRNParser.Error, .invalidLength)
        }
    }
    
    // 숫자가 아닌 문자가 포함되었을 때
    func test_nonNumericFirstPart() {
        XCTAssertThrowsError(try sut.parse(first: "97AB15", lastDigit: "1")) { error in
            XCTAssertEqual(error as? RRNParser.Error, .invalidFormat)
        }
    }
    
    func test_년도에문자가포함되었을때() {
        XCTAssertThrowsError(try sut.parse(first: "AB0515", lastDigit: "1")) { error in
            XCTAssertEqual(error as? RRNParser.Error, .invalidFormat)
        }
    }
    
    // 마지막 자리수가 1자리 숫자가 아닐 때
    func test_invalidLastDigitFormat() {
        XCTAssertThrowsError(try sut.parse(first: "970515", lastDigit: "12")) { error in
            XCTAssertEqual(error as? RRNParser.Error, .invalidLastDigit)
        }
    }
    
    // 마지막 자리수가 1~4 범위를 벗어났을 때
    func test_invalidLastDigitOutOfRange() {
        XCTAssertThrowsError(try sut.parse(first: "970515", lastDigit: "9")) { error in
            XCTAssertEqual(error as? RRNParser.Error, .invalidLastDigit)
        }
    }
    
    // 존재하지 않는 월 (예: 13월)
    func test_invalidMonth() {
        XCTAssertThrowsError(try sut.parse(first: "971315", lastDigit: "1")) { error in
            XCTAssertEqual(error as? RRNParser.Error, .invalidMonth)
        }
    }
    
    // 존재하지 않는 일 (예: 2월 30일)
    func test_invalidDay() {
        XCTAssertThrowsError(try sut.parse(first: "970230", lastDigit: "1")) { error in
            XCTAssertEqual(error as? RRNParser.Error, .invalidDay)
        }
    }
    
    // 정상 케이스 (1900년대)
    func test_validBirthInfo_1900s() throws {
        let result = try sut.parse(first: "970515", lastDigit: "1")
        XCTAssertEqual(result.year, 1997)
        XCTAssertEqual(result.month, 5)
        XCTAssertEqual(result.day, 15)
        XCTAssertEqual(result.age, 28)
        XCTAssertEqual(result.korAge, 29)
    }
    
    //정상 케이스(아직 생일 안지났을때)
    func test_생일이아직안지났을때() throws {
        let result = try sut.parse(first: "971215", lastDigit: "1")
        XCTAssertEqual(result.year, 1997)
        XCTAssertEqual(result.month, 12)
        XCTAssertEqual(result.day, 15)
        XCTAssertEqual(result.age, 27)
        XCTAssertEqual(result.korAge, 29)
    }
    
    // 정상 케이스 (2000년대)
    func test_validBirthInfo_2000s() throws {
        let result = try sut.parse(first: "050101", lastDigit: "4")
        XCTAssertEqual(result.year, 2005)
        XCTAssertEqual(result.month, 1)
        XCTAssertEqual(result.day, 1)
        XCTAssertGreaterThan(result.age, 0)
    }
    
    func test_아직태어난지1년이지나지않았을때() throws {
        let result = try sut.parse(first: "250101", lastDigit: "3")
        XCTAssertEqual(result.year, 2025)
        XCTAssertEqual(result.month, 1)
        XCTAssertEqual(result.day, 1)
        XCTAssertEqual(result.age, 0)
        XCTAssertEqual(result.korAge, 1)
    }
}
