import DataStream
import Foundation
import XCTest
@testable import WindowsDataTypes

final class FILETIMETests: XCTestCase {
    /// `Date` stores a Double of seconds since 2001, which near the present resolves about 120 ns.
    private let tick = 2e-7

    private func filetime(_ rawValue: UInt64) -> FILETIME {
        return FILETIME(dwLowDateTime: UInt32(truncatingIfNeeded: rawValue), dwHighDateTime: UInt32(rawValue >> 32))
    }

    func testReadsLittleEndianHalves() throws {
        var dataStream = DataStream([0xD2, 0xCE, 0xE3, 0x51, 0xE2, 0x89, 0xDD, 0x01])
        let time = try FILETIME(dataStream: &dataStream)
        XCTAssertEqual(0x51E3CED2, time.dwLowDateTime)
        XCTAssertEqual(0x01DD89E2, time.dwHighDateTime)
        XCTAssertEqual(0x01DD89E251E3CED2, time.rawValue)
        XCTAssertEqual("134415169020481234", time.description)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    func testEpochs() {
        // 1601-01-01, the FILETIME epoch.
        XCTAssertEqual(-11_644_473_600, filetime(0).date.timeIntervalSince1970)
        // 1970-01-01, the Unix epoch.
        XCTAssertEqual(0, filetime(116_444_736_000_000_000).date.timeIntervalSince1970)
        // 2001-01-01, Foundation's reference date.
        XCTAssertEqual(0, filetime(126_227_808_000_000_000).date.timeIntervalSinceReferenceDate)
    }

    func testKeepsFractionsOfASecond() {
        // 1.5 seconds after the Unix epoch. This used to lose the half second.
        XCTAssertEqual(1.5, filetime(116_444_736_015_000_000).date.timeIntervalSince1970)

        // 2026-12-12 02:41:42.0481234 UTC.
        let date = filetime(134_415_169_020_481_234).date
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        XCTAssertEqual(2026, components.year)
        XCTAssertEqual(12, components.month)
        XCTAssertEqual(12, components.day)
        XCTAssertEqual(2, components.hour)
        XCTAssertEqual(41, components.minute)
        XCTAssertEqual(42, components.second)
        let wholeSeconds = date.timeIntervalSinceReferenceDate.rounded(.down)
        XCTAssertEqual(0.0481234, date.timeIntervalSinceReferenceDate - wholeSeconds, accuracy: tick)
    }

    func testOneTickApart() {
        // Neighbouring ticks near the present stay in order and about 100 ns apart.
        let earlier = filetime(134_415_169_020_481_234).date
        let later = filetime(134_415_169_020_481_235).date
        XCTAssertLessThanOrEqual(earlier, later)
        XCTAssertEqual(1e-7, later.timeIntervalSince(earlier), accuracy: tick)
    }

    func testBeforeTheReferenceDate() {
        // 1999-12-31 23:59:59.75 UTC: the fraction must count forward from the whole second, not back.
        let date = filetime(125_911_583_997_500_000).date
        XCTAssertEqual(946_684_799.75, date.timeIntervalSince1970, accuracy: tick)
    }

    func testLargestValueDoesNotTrap() {
        // 30828-09-14, the last FILETIME.
        let date = filetime(UInt64.max).date
        XCTAssertGreaterThan(date.timeIntervalSince1970, 900_000_000_000)
    }

    func testFromDate() {
        // The values in the tests above, converted back.
        for rawValue: UInt64 in [0, 125_911_583_997_500_000, 134_415_169_020_481_234, 116_444_736_000_000_000] {
            XCTAssertEqual(rawValue, FILETIME(filetime(rawValue).date).rawValue, "\(rawValue)")
        }
        XCTAssertEqual(116_444_736_000_000_000, FILETIME(Date(timeIntervalSince1970: 0)).rawValue)
        XCTAssertEqual(FILETIME(rawValue: 42), filetime(42))
    }

    func testFromDatesOutsideTheRange() {
        XCTAssertEqual(0, FILETIME(Date(timeIntervalSince1970: -20_000_000_000)).rawValue)
        XCTAssertEqual(0, FILETIME(Date.distantPast).rawValue)
        XCTAssertEqual(UInt64(Int64.max), FILETIME(Date(timeIntervalSince1970: 1e15)).rawValue)
    }

    func testWrite() throws {
        var output = OutputDataStream()
        filetime(0x0102_0304_0506_0708).write(to: &output)
        XCTAssertEqual([0x08, 0x07, 0x06, 0x05, 0x04, 0x03, 0x02, 0x01], [UInt8](output.data))
        var input = DataStream(output.data)
        XCTAssertEqual(filetime(0x0102_0304_0506_0708), try FILETIME(dataStream: &input))
    }

    func testNullGUID() {
        XCTAssertEqual("00000000-0000-0000-0000-000000000000", GUID.null.description)
        XCTAssertEqual(GUID(0, 0, 0, [0, 0, 0, 0, 0, 0, 0, 0]), GUID.null)
    }
}
