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
    }
    
    /// YYMMDD 형식 앞 6자리를 받아서 (year, month, day) 반환
    static public func parse(first: String) throws -> BirthInfo {
        guard first.count == 6 else {
            throw Error.invalidLength
        }
        guard first.allSatisfy({ $0.isNumber }) else {
            throw Error.invalidFormat
        }

        let yy = Int(first.prefix(2))!
        let monthStr = first.dropFirst(2).prefix(2)
        let dayStr = first.suffix(2)

        // Heuristic: If yy > current year % 100, then 1900s, else 2000s
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Seoul") ?? .current
        let currentYear = calendar.component(.year, from: Date())
        let currentYY = currentYear % 100
        let century = (yy > currentYY) ? 1900 : 2000
        let birthYear = century + yy

        guard let month = Int(monthStr), (1...12).contains(month) else {
            throw Error.invalidMonth
        }

        guard let monthStart = calendar.date(from: DateComponents(year: birthYear, month: month, day: 1)),
              let dayRange = calendar.range(of: .day, in: .month, for: monthStart),
              let day = Int(dayStr), dayRange.contains(day) else {
            throw Error.invalidDay
        }

        // age calculation
        let today = Date()
        let todayComponents = calendar.dateComponents([.year, .month, .day], from: today)
        var age = (todayComponents.year ?? birthYear) - birthYear
        if let curMonth = todayComponents.month, let curDay = todayComponents.day {
            if curMonth < month || (curMonth == month && curDay < day) {
                age -= 1
            }
        }
        if age < 0 { age = 0 }

        return BirthInfo(year: birthYear, month: month, day: day, age: age)
    }
    
    static public func parse(lastDigit: String) throws -> Gender {
        guard lastDigit.count == 1,
              lastDigit.allSatisfy({ $0.isNumber }),
              let lastDigitInt = Int(lastDigit)
        else {
            throw Error.invalidLastDigit
        }
        
        return [1,3].contains(lastDigitInt) ? .male: .female
    }
}
