//
//  SpecTests.swift
//
//  Checks against [MS-DTYP] and its examples.
//

import DataStream
import Foundation
import XCTest
@testable import WindowsDataTypes

final class SpecTests: XCTestCase {
    // MARK: - [MS-DTYP] 2.3.4 GUID

    /// The [RFC4122] UUID that [MS-DTYP] 2.3.4.3 uses as its example, in packet (little-endian) form.
    private let exampleBytes: [UInt8] = [0xAE, 0x4F, 0x1D, 0xF8, 0xEC, 0x7D, 0xD0, 0x11, 0xA7, 0x65, 0x00, 0xA0, 0xC9, 0x1E, 0x6B, 0xF6]

    func testGUIDPacketRepresentation() throws {
        var dataStream = DataStream(exampleBytes)
        let guid = try GUID(dataStream: &dataStream)
        XCTAssertEqual(0, dataStream.remainingCount)
        XCTAssertEqual(0xF81D4FAE, guid.data1)
        XCTAssertEqual(0x7DEC, guid.data2)
        XCTAssertEqual(0x11D0, guid.data3)
        XCTAssertEqual([0xA7, 0x65, 0x00, 0xA0, 0xC9, 0x1E, 0x6B, 0xF6], guid.data4)
        XCTAssertEqual("F81D4FAE-7DEC-11D0-A765-00A0C91E6BF6", guid.description)

        var output = OutputDataStream()
        guid.write(to: &output)
        XCTAssertEqual(Data(exampleBytes), output.data)
    }

    func testGUIDBigEndianFields() throws {
        let bytes: [UInt8] = [0xF8, 0x1D, 0x4F, 0xAE, 0x7D, 0xEC, 0x11, 0xD0, 0xA7, 0x65, 0x00, 0xA0, 0xC9, 0x1E, 0x6B, 0xF6]
        var dataStream = DataStream(bytes)
        let guid = try GUID(dataStream: &dataStream, endianess: .bigEndian)
        XCTAssertEqual("F81D4FAE-7DEC-11D0-A765-00A0C91E6BF6", guid.description)

        var output = OutputDataStream()
        guid.write(to: &output, endianess: .bigEndian)
        XCTAssertEqual(Data(bytes), output.data)
    }

    func testGUIDInitializersAgree() throws {
        var dataStream = DataStream(exampleBytes)
        let parsed = try GUID(dataStream: &dataStream)
        let fromBytes = GUID(0xF81D4FAE, 0x7DEC, 0x11D0, [0xA7, 0x65, 0x00, 0xA0, 0xC9, 0x1E, 0x6B, 0xF6])
        let fromParts = GUID(0xF81D4FAE, 0x7DEC, 0x11D0, 0xA765, 0x00A0C91E6BF6)
        let fromEleven = GUID(0xF81D4FAE, 0x7DEC, 0x11D0, 0xA7, 0x65, 0x00, 0xA0, 0xC9, 0x1E, 0x6B, 0xF6)
        // Data4 as an integer whose least significant byte is Data4's first byte.
        let fromInteger = GUID(0xF81D4FAE, 0x7DEC, 0x11D0, UInt64(0xF66B1EC9A00065A7))
        for guid in [fromBytes, fromParts, fromEleven, fromInteger] {
            XCTAssertEqual(parsed, guid)
            XCTAssertEqual(parsed.hashValue, guid.hashValue)
            XCTAssertEqual(parsed.description, guid.description)
        }
    }

    func testGUIDData4CanBeChanged() {
        var guid = GUID(0x00020329, 0x0000, 0x0000, 0xC000, 0x000000000046)
        XCTAssertEqual("00020329-0000-0000-C000-000000000046", guid.description)
        guid.data4[7] = 0x47
        XCTAssertEqual("00020329-0000-0000-C000-000000000047", guid.description)
        guid.data4 = [1, 2, 3, 4, 5, 6, 7, 8]
        XCTAssertEqual("00020329-0000-0000-0102-030405060708", guid.description)
    }

    func testGUIDDescriptionPadsEveryField() {
        XCTAssertEqual("00000000-0000-0000-0000-000000000000", GUID(0, 0, 0, 0, 0).description)
        XCTAssertEqual("FFFFFFFF-FFFF-FFFF-FFFF-FFFFFFFFFFFF", GUID(.max, .max, .max, .max, 0xFFFF_FFFF_FFFF).description)
        XCTAssertEqual("00000001-0002-0003-0004-000000000005", GUID(1, 2, 3, 4, 5).description)
    }

    func testGUIDEquality() {
        let a = GUID(1, 2, 3, 4, 5)
        XCTAssertEqual(a, GUID(1, 2, 3, 4, 5))
        XCTAssertNotEqual(a, GUID(1, 2, 3, 4, 6))
        XCTAssertNotEqual(a, GUID(1, 2, 3, 5, 5))
        XCTAssertNotEqual(a, GUID(1, 2, 4, 4, 5))
        XCTAssertEqual(2, Set([a, GUID(1, 2, 3, 4, 5), GUID(9, 2, 3, 4, 5)]).count)
    }

    func testGUIDNeedsSixteenBytes() {
        var dataStream = DataStream(Array(exampleBytes.prefix(15)))
        XCTAssertThrowsError(try GUID(dataStream: &dataStream))
    }

    // MARK: - [MS-DTYP] 2.4.2 SID

    func testSIDStringForm() throws {
        // S-1-5-32-544, the Administrators group.
        var dataStream = DataStream([0x01, 0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x05, 0x20, 0x00, 0x00, 0x00, 0x20, 0x02, 0x00, 0x00])
        let sid = try SID(dataStream: &dataStream, endianess: .littleEndian)
        XCTAssertEqual("S-1-5-32-544", sid.description)
        XCTAssertEqual(5, sid.identifierAuthority.rawValue)
        XCTAssertEqual(SID(identifierAuthority: .SECURITY_NT_AUTHORITY, subAuthority: [32, 544]), sid)

        XCTAssertEqual("S-1-1-0", SID(identifierAuthority: .WORLD_SID_AUTHORITY, subAuthority: [0]).description)
        XCTAssertEqual("S-1-16-12288", SID(identifierAuthority: .SECURITY_MANDATORY_LABEL_AUTHORITY, subAuthority: [12288]).description)
        XCTAssertEqual("S-1-5-21-4294967295", SID(identifierAuthority: .SECURITY_NT_AUTHORITY, subAuthority: [21, .max]).description)
    }

    func testSIDIdentifierAuthorityIsHexadecimalFrom2To32() {
        // Below 2^32: decimal, with no leading zeros.
        let below = SID_IDENTIFIER_AUTHORITY(value: (0x00, 0x00, 0xFF, 0xFF, 0xFF, 0xFF))
        XCTAssertEqual(0xFFFF_FFFF, below.rawValue)
        XCTAssertEqual("S-1-4294967295-7", SID(identifierAuthority: below, subAuthority: [7]).description)
        // 2^32 and above: "0x" and 12 hexadecimal digits.
        let above = SID_IDENTIFIER_AUTHORITY(value: (0x00, 0x01, 0x00, 0x00, 0x00, 0x00))
        XCTAssertEqual("S-1-0x000100000000-7", SID(identifierAuthority: above, subAuthority: [7]).description)
        let largest = SID_IDENTIFIER_AUTHORITY(value: (0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF))
        XCTAssertEqual("S-1-0xFFFFFFFFFFFF-7", SID(identifierAuthority: largest, subAuthority: [7]).description)
    }

    func testSIDRevisionMustBeOne() {
        var dataStream = DataStream([0x02, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x05, 0x20, 0x00, 0x00, 0x00])
        XCTAssertThrowsError(try SID(dataStream: &dataStream, endianess: .littleEndian))
    }

    func testSIDHasAtMostFifteenSubAuthorities() throws {
        let header: [UInt8] = [0x01, 0x0F, 0x00, 0x00, 0x00, 0x00, 0x00, 0x05]
        var fifteen = DataStream(header + [UInt8](repeating: 0x01, count: 15 * 4))
        let sid = try SID(dataStream: &fifteen, endianess: .littleEndian)
        XCTAssertEqual(15, sid.subAuthority.count)
        XCTAssertEqual(0, fifteen.remainingCount)

        var sixteen = DataStream([0x01, 0x10, 0x00, 0x00, 0x00, 0x00, 0x00, 0x05] + [UInt8](repeating: 0x01, count: 16 * 4))
        XCTAssertThrowsError(try SID(dataStream: &sixteen, endianess: .littleEndian))
    }

    func testSIDBigEndianSubAuthorities() throws {
        var dataStream = DataStream([0x01, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x05, 0x00, 0x00, 0x00, 0x20])
        XCTAssertEqual("S-1-5-32", try SID(dataStream: &dataStream, endianess: .bigEndian).description)
    }

    // MARK: - [MS-DTYP] 2.3.13 SYSTEMTIME

    func testSYSTEMTIME() throws {
        var dataStream = DataStream([0xE2, 0x07, 0x03, 0x00, 0x00, 0x00, 0x0B, 0x00, 0x02, 0x00, 0x1E, 0x00, 0x2D, 0x00, 0xE7, 0x03])
        let time = try SYSTEMTIME(dataStream: &dataStream)
        XCTAssertEqual(SYSTEMTIME(wYear: 2018, wMonth: 3, wDayOfWeek: 0, wDay: 11, wHour: 2, wMinute: 30, wSecond: 45, wMilliseconds: 999), time)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    // MARK: - [MS-DTYP] 2.3.2 EVENT_HEADER

    func testEventHeaderFlagsCombine() {
        // "This member can contain one or more of the following flags."
        let flags = EVENT_HEADER_FLAG(rawValue: 0x0241)
        XCTAssertTrue(flags.contains(.extendedInfo))
        XCTAssertTrue(flags.contains(.sixtyFourBitHeader))
        XCTAssertTrue(flags.contains(.processorIndex))
        XCTAssertFalse(flags.contains(.privateSession))
        XCTAssertEqual(flags, [.extendedInfo, .sixtyFourBitHeader, .processorIndex])
        XCTAssertEqual(EVENT_HEADER_PROPERTY(rawValue: 0x3), [.xml, .forwardedXml])
    }

    func testEventHeaderTimeUnion() {
        let union = EVENT_HEADER.TimeUnion(processorTime: 0x0000_0002_0000_0001)
        XCTAssertEqual(1, union.publicSession.kernelTime)
        XCTAssertEqual(2, union.publicSession.userTime)
    }

    // MARK: - Integer structures

    func testIntegerStructures() throws {
        var dataStream = DataStream([0x09, 0x04, 0x01, 0x00,
                                     0x01, 0x00, 0x00, 0x00, 0xFF, 0xFF, 0xFF, 0xFF,
                                     0xFE, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF,
                                     0xFE, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF,
                                     0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00])
        let lcid = try LCID(dataStream: &dataStream)
        XCTAssertEqual(0x00010409, lcid.rawValue)
        XCTAssertEqual(0x0409, lcid.languageId)
        XCTAssertEqual(1, lcid.sortId)
        let luid = try LUID(dataStream: &dataStream)
        XCTAssertEqual(1, luid.lowPart)
        XCTAssertEqual(-1, luid.highPart)
        XCTAssertEqual(-2, try LARGE_INTEGER(dataStream: &dataStream).rawValue)
        XCTAssertEqual(0xFFFF_FFFF_FFFF_FFFE, try ULARGE_INTEGER(dataStream: &dataStream).rawValue)
        let value = try UINT128(dataStream: &dataStream)
        XCTAssertEqual(1, value.lower)
        XCTAssertEqual(2, value.upper)
        XCTAssertEqual(0, dataStream.remainingCount)
    }

    func testObjectTypeListLevels() {
        // "There can be a maximum of five levels numbered zero through four."
        let list = OBJECT_TYPE_LIST(level: OBJECT_TYPE_LIST.ACCESS(rawValue: 3), remaining: .genericRead, objectType: GUID(1, 2, 3, 4, 5))
        XCTAssertEqual(3, list.level.rawValue)
        XCTAssertEqual(OBJECT_TYPE_LIST.ACCESS.maxLevel.rawValue, 4)
    }

    // MARK: - Robustness

    func testParsersThrowOnRandomInput() {
        var generator = SystemRandomNumberGenerator()
        for _ in 0..<20_000 {
            let bytes = (0..<Int.random(in: 0...80, using: &generator)).map { _ in UInt8.random(in: 0...255, using: &generator) }
            for parse: (inout DataStream) throws -> Void in [
                { _ = try GUID(dataStream: &$0) },
                { _ = try GUID(dataStream: &$0, endianess: .bigEndian) },
                { _ = try SID(dataStream: &$0, endianess: .littleEndian).description },
                { _ = try FILETIME(dataStream: &$0).date },
                { _ = try SYSTEMTIME(dataStream: &$0) },
                { _ = try LCID(dataStream: &$0) },
                { _ = try UINT128(dataStream: &$0) },
            ] {
                var dataStream = DataStream(bytes)
                _ = try? parse(&dataStream)
            }
        }
    }

    static var allTests = [
        ("testGUIDPacketRepresentation", testGUIDPacketRepresentation),
        ("testGUIDBigEndianFields", testGUIDBigEndianFields),
        ("testGUIDInitializersAgree", testGUIDInitializersAgree),
        ("testGUIDData4CanBeChanged", testGUIDData4CanBeChanged),
        ("testGUIDDescriptionPadsEveryField", testGUIDDescriptionPadsEveryField),
        ("testGUIDEquality", testGUIDEquality),
        ("testGUIDNeedsSixteenBytes", testGUIDNeedsSixteenBytes),
        ("testSIDStringForm", testSIDStringForm),
        ("testSIDIdentifierAuthorityIsHexadecimalFrom2To32", testSIDIdentifierAuthorityIsHexadecimalFrom2To32),
        ("testSIDRevisionMustBeOne", testSIDRevisionMustBeOne),
        ("testSIDHasAtMostFifteenSubAuthorities", testSIDHasAtMostFifteenSubAuthorities),
        ("testSIDBigEndianSubAuthorities", testSIDBigEndianSubAuthorities),
        ("testSYSTEMTIME", testSYSTEMTIME),
        ("testEventHeaderFlagsCombine", testEventHeaderFlagsCombine),
        ("testEventHeaderTimeUnion", testEventHeaderTimeUnion),
        ("testIntegerStructures", testIntegerStructures),
        ("testObjectTypeListLevels", testObjectTypeListLevels),
        ("testParsersThrowOnRandomInput", testParsersThrowOnRandomInput),
    ]
}
