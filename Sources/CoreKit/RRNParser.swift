// The Swift Programming Language
// https://docs.swift.org/swift-book

import Foundation

public struct RRNParser {
    
    public enum Error: Swift.Error {
        case invalidFormat
        case invalidLength
        case invalidYear
        case invalidMonth
        case invalidDay
        case invalidLastDigit
    }
    
    public enum Gender {
        case male
        case female
    }
    
    public struct BirthInfo {
        public let year: Int
        public let month: Int
        public let day: Int
        public let age: Int
        public var korAge: Int {
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = TimeZone(identifier: "Asia/Seoul") ?? .current
            let currentYear = calendar.component(.year, from: Date())
            let value = (currentYear - year) + 1
            return max(0, value)
        }
        
        public let gender: Gender
    }
    
    /// YYMMDD 형식 앞 6자리를 받아서 (year, month, day) 반환
    static public func parse(first: String, lastDigit: String) throws -> BirthInfo {
        
        guard first.count == 6 else {
            throw Error.invalidLength
        }

        guard first.allSatisfy({ $0.isNumber }) else {
            throw Error.invalidFormat
        }
        
        guard lastDigit.count == 1, let lastDigitInt = Int(lastDigit), (1...4).contains(lastDigitInt) else {
            throw Error.invalidLastDigit
        }
        
        // 1. birth(century + yy) parse & validate
        let century = (3...4).contains(lastDigitInt) ? 2000 : 1900
        let yy = Int(first.prefix(2))!
        
        let birthYear = century + yy
        
        
        // 2) Month parse & validate
        let monthStr = first.dropFirst(2).prefix(2)
        
        let dayStr = first.suffix(2)

        // 1~12월 사이의 숫자가 입력되어있는지 검증
        guard let month = Int(monthStr), (1...12).contains(month) else {
            throw Error.invalidMonth
        }
        
        // 3) Day parse & validate
        
        // 서울 시간대 기준으로 캘린더 생성
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Seoul") ?? .current

        // 해당년도의 월의 일수를 캘린더를 사용하여 입력된 일이 유효한지 검증
        guard let monthStart = calendar.date(from: DateComponents(year: birthYear, month: month, day: 1)),
              let dayRange = calendar.range(of: .day, in: .month, for: monthStart),
              let day = Int(dayStr), dayRange.contains(day) else {
            throw Error.invalidDay
        }

        // 4) age calculate
        let today = Date()
        let todayComponents = calendar.dateComponents([.year, .month, .day], from: today)
        var age = (todayComponents.year ?? birthYear) - birthYear
        if let curMonth = todayComponents.month, let curDay = todayComponents.day {
            if curMonth < month || (curMonth == month && curDay < day) {
                age -= 1
            }
        }
        if age < 0 { age = 0 }
        
        let gender: Gender = [1,3].contains(lastDigitInt) ? .male : .female

        return BirthInfo(year: birthYear, month: month, day: day, age: age, gender: gender)
    }
}
