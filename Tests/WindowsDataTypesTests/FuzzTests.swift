//
//  FuzzTests.swift
//
//
//  These types are read from files written by other programs, so any bytes can arrive. Reading must throw, never crash,
//  and so must using what was read: descriptions, dates and the other computed values.
//
//  Each run is the same. The default takes well under a second; set FUZZ_ITERATIONS for a long run, for example
//  FUZZ_ITERATIONS=1000000 swift test --filter FuzzTests.
//

import DataStream
import Foundation
import WindowsDataTypes
import XCTest

final class FuzzTests: XCTestCase {
    /// SplitMix64: the same sequence on every platform, so a failure can be reproduced.
    struct Generator: RandomNumberGenerator {
        var state: UInt64

        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            return z ^ (z >> 31)
        }
    }

    private static var iterations: Int {
        return ProcessInfo.processInfo.environment["FUZZ_ITERATIONS"].flatMap(Int.init) ?? 5_000
    }

    /// Every type that reads itself from a DataStream, and everything computed from it.
    private static let parsers: [(String, @Sendable (inout DataStream) throws -> Void)] = [
        ("FILETIME", { _ = try FILETIME(dataStream: &$0).date.description }),
        ("FILETIME description", { _ = try FILETIME(dataStream: &$0).description }),
        ("SYSTEMTIME", { _ = try SYSTEMTIME(dataStream: &$0) }),
        ("GUID little-endian", { _ = try GUID(dataStream: &$0, endianess: .littleEndian).description }),
        ("GUID big-endian", { _ = try GUID(dataStream: &$0, endianess: .bigEndian).description }),
        ("SID little-endian", { _ = try SID(dataStream: &$0, endianess: .littleEndian).description }),
        ("SID big-endian", { _ = try SID(dataStream: &$0, endianess: .bigEndian).description }),
        ("SID_IDENTIFIER_AUTHORITY", { _ = try SID_IDENTIFIER_AUTHORITY(dataStream: &$0).hashValue }),
        ("LCID", { let lcid = try LCID(dataStream: &$0); _ = (lcid.languageId, lcid.sortId) }),
        ("LARGE_INTEGER", { _ = try LARGE_INTEGER(dataStream: &$0).rawValue }),
        ("ULARGE_INTEGER", { _ = try ULARGE_INTEGER(dataStream: &$0).rawValue }),
        ("UINT128", { _ = try UINT128(dataStream: &$0) }),
        ("LUID", { _ = try LUID(dataStream: &$0) }),
    ]

    /// Bytes that matter to these types: zero, all ones, the sign bit, and the SID revision and authority values.
    private static func input(using g: inout Generator) -> [UInt8] {
        let count = Int.random(in: 0...72, using: &g)
        return (0..<count).map { _ in
            Bool.random(using: &g) ? [0x00, 0x01, 0x05, 0x0F, 0x10, 0x7F, 0x80, 0xFF].randomElement(using: &g)! : UInt8.random(in: 0...255, using: &g)
        }
    }

    func testDamagedInput() {
        for (index, (name, parse)) in Self.parsers.enumerated() {
            var g = Generator(state: 0x3D70 &+ UInt64(index))
            var parsed = 0
            for _ in 0..<Self.iterations {
                var stream = DataStream(Self.input(using: &g))
                if (try? parse(&stream)) != nil {
                    parsed += 1
                }
            }
            // Most inputs are long enough to read, so a parser that never succeeds isn't being tested.
            XCTAssertGreaterThan(parsed, 0, name)
        }
    }

    /// The extremes of each fixed-size type read and describe themselves.
    func testExtremes() throws {
        for byte in [UInt8(0x00), 0xFF] {
            for (name, parse) in Self.parsers where !name.hasPrefix("SID") {
                var stream = DataStream([UInt8](repeating: byte, count: 64))
                XCTAssertNoThrow(try parse(&stream), "\(name), all 0x\(String(byte, radix: 16))")
            }
        }
    }
}
