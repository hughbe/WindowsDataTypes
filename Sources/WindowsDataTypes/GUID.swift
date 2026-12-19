//
//  GUID.swift
//
//
//  Created by Hugh Bellamy on 06/10/2020.
//

import DataStream

/// [MS-DTYP] 2.3 Common Data Structures
/// This section contains common data structures that are defined in either C, C++, or ABNF.
/// [MS-DTYP] 2.3.4 GUID and UUID
/// A GUID, also known as a UUID, is a 16-byte structure, intended to serve as a unique identifier for an object. There are three representations
/// of a GUID, as described in the following sections.
/// [MS-DTYP] 2.3.4.2 GUID--Packet Representation
/// The packet version is used within block protocols. The following diagram represents a GUID as an opaque sequence of bytes.
public struct GUID: CustomStringConvertible, Hashable, Sendable {
    /// Data1 (4 bytes): The value of the Data1 member (section 2.3.4), in little-endian byte order.
    public var data1: UInt32

    /// Data2 (2 bytes): The value of the Data2 member (section 2.3.4), in little-endian byte order.
    public var data2: UInt16

    /// Data3 (2 bytes): The value of the Data3 member (section 2.3.4), in little-endian byte order.
    public var data3: UInt16

    /// Data4's 8 bytes, the first in the most significant position. Kept as an integer rather than an
    /// array so a GUID needs no heap allocation, and hashing and comparing are a few integer operations.
    @usableFromInline
    internal var data4Bits: UInt64

    /// Data4 (8 bytes): The value of the Data4 member (section 2.3.4), in little-endian byte order.
    /// Always 8 bytes.
    public var data4: [UInt8] {
        get {
            return (0..<8).map { UInt8(truncatingIfNeeded: data4Bits >> (56 - 8 * UInt64($0))) }
        }
        set {
            data4Bits = GUID.bits(newValue)
        }
    }

    private static func bits(_ data4: [UInt8]) -> UInt64 {
        precondition(data4.count == 8, "A GUID's Data4 is 8 bytes, not \(data4.count)")
        return data4.reduce(0) { $0 << 8 | UInt64($1) }
    }

    @inlinable
    internal init(data1: UInt32, data2: UInt16, data3: UInt16, data4Bits: UInt64) {
        self.data1 = data1
        self.data2 = data2
        self.data3 = data3
        self.data4Bits = data4Bits
    }

    /// The GUID whose bytes are all zero, which Windows calls GUID_NULL. Storages and objects that have no class ID use
    /// it.
    public static let null = GUID(data1: 0, data2: 0, data3: 0, data4Bits: 0)

    /// `data4` must be 8 bytes.
    public init(_ data1: UInt32, _ data2: UInt16, _ data3: UInt16, _ data4: [UInt8]) {
        self.init(data1: data1, data2: data2, data3: data3, data4Bits: GUID.bits(data4))
    }

    /// Data4 as an integer whose least significant byte is Data4's first byte.
    @inlinable
    public init(_ data1: UInt32, _ data2: UInt16, _ data3: UInt16, _ data4: UInt64) {
        self.init(data1: data1, data2: data2, data3: data3, data4Bits: data4.byteSwapped)
    }

    /// The GUID written as `data1-data2-data3-data4-data5`: `data4` is Data4's first two bytes and
    /// `data5` the other six, each most significant byte first.
    @inlinable
    public init(_ data1: UInt32, _ data2: UInt16, _ data3: UInt16, _ data4: UInt16, _ data5: UInt64) {
        self.init(data1: data1, data2: data2, data3: data3, data4Bits: UInt64(data4) << 48 | data5)
    }

    @inlinable
    public init(_ data1: UInt32,
                _ data2: UInt16,
                _ data3: UInt16,
                _ data4: UInt8,
                _ data5: UInt8,
                _ data6: UInt8,
                _ data7: UInt8,
                _ data8: UInt8,
                _ data9: UInt8,
                _ data10: UInt8,
                _ data11: UInt8) {
        let high = UInt64(data4) << 56 | UInt64(data5) << 48 | UInt64(data6) << 40 | UInt64(data7) << 32
        let low = UInt64(data8) << 24 | UInt64(data9) << 16 | UInt64(data10) << 8 | UInt64(data11)
        self.init(data1: data1, data2: data2, data3: data3, data4Bits: high | low)
    }

    @inlinable
    public init(dataStream: inout DataStream, endianess: Endianess = .littleEndian) throws {
        /// Data1 (4 bytes): The value of the Data1 member (section 2.3.4), in little-endian byte order.
        let data1: UInt32 = try dataStream.read(endianess: endianess)

        /// Data2 (2 bytes): The value of the Data2 member (section 2.3.4), in little-endian byte order.
        let data2: UInt16 = try dataStream.read(endianess: endianess)

        /// Data3 (2 bytes): The value of the Data3 member (section 2.3.4), in little-endian byte order.
        let data3: UInt16 = try dataStream.read(endianess: endianess)

        /// Data4 (8 bytes): The value of the Data4 member (section 2.3.4), in little-endian byte order.
        /// These are single bytes, so their order doesn't depend on the endianness.
        let data4Bits: UInt64 = try dataStream.read(endianess: .bigEndian)
        self.init(data1: data1, data2: data2, data3: data3, data4Bits: data4Bits)
    }

    /// [MS-DTYP] 2.3.4.3: the string form of a UUID ([RFC4122] section 3), in upper case, without braces.
    public var description: String {
        if #available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *) {
            return String(unsafeUninitializedCapacity: 36) { buffer in
                writeDescription(to: buffer)
                return 36
            }
        }

        var bytes = [UInt8](repeating: 0, count: 36)
        bytes.withUnsafeMutableBufferPointer { writeDescription(to: $0) }
        return String(decoding: bytes, as: UTF8.self)
    }

    /// Writes the 36 characters of `description`.
    private func writeDescription(to buffer: UnsafeMutableBufferPointer<UInt8>) {
        let digits: StaticString = "0123456789ABCDEF"
        digits.withUTF8Buffer { digits in
            func put(_ value: UInt64, digitCount: Int, at offset: Int) {
                for i in 0..<digitCount {
                    let shift = UInt64(4 * (digitCount - 1 - i))
                    buffer[offset + i] = digits[Int((value >> shift) & 0xF)]
                }
            }

            put(UInt64(data1), digitCount: 8, at: 0)
            buffer[8] = UInt8(ascii: "-")
            put(UInt64(data2), digitCount: 4, at: 9)
            buffer[13] = UInt8(ascii: "-")
            put(UInt64(data3), digitCount: 4, at: 14)
            buffer[18] = UInt8(ascii: "-")
            put(data4Bits >> 48, digitCount: 4, at: 19)
            buffer[23] = UInt8(ascii: "-")
            put(data4Bits & 0xFFFF_FFFF_FFFF, digitCount: 12, at: 24)
        }
    }

    @inlinable
    public func write(to dataStream: inout OutputDataStream, endianess: Endianess = .littleEndian) {
        dataStream.write(data1, endianess: endianess)
        dataStream.write(data2, endianess: endianess)
        dataStream.write(data3, endianess: endianess)
        dataStream.write(data4Bits, endianess: .bigEndian)
    }
}
