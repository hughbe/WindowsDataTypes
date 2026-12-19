//
//  FILETIME.swift
//  
//
//  Created by Hugh Bellamy on 06/10/2020.
//

import DataStream
import Foundation

/// [MS-DTYP] 2.3.3 FILETIME
/// The FILETIME structure is a 64-bit value that represents the number of 100-nanosecond intervals that
/// have elapsed since January 1, 1601, Coordinated Universal Time (UTC).
public struct FILETIME: CustomStringConvertible, Hashable, Sendable {
    /// dwLowDateTime: A 32-bit unsigned integer that contains the low-order bits of the file time.
    public var dwLowDateTime: UInt32
    
    /// dwHighDateTime: A 32-bit unsigned integer that contains the high-order bits of the file time.
    public var dwHighDateTime: UInt32
    
    public init(dwLowDateTime: UInt32, dwHighDateTime: UInt32) {
        self.dwLowDateTime = dwLowDateTime
        self.dwHighDateTime = dwHighDateTime
    }
    
    /// The time `rawValue` 100-nanosecond intervals after 1 January 1601 UTC.
    @inlinable
    public init(rawValue: UInt64) {
        self.dwLowDateTime = UInt32(truncatingIfNeeded: rawValue)
        self.dwHighDateTime = UInt32(truncatingIfNeeded: rawValue >> 32)
    }

    /// `date` to the nearest 100-nanosecond tick. A `Date` far from 2001 is less precise than a tick, so converting a
    /// FILETIME to a `Date` and back can change it by a few ticks. Dates before 1601 are 0, the earliest time a FILETIME
    /// can hold.
    public init(_ date: Date) {
        let ticksPerSecond: Int64 = 10_000_000
        let secondsFrom1601To2001: Int64 = 12_622_780_800
        let interval = date.timeIntervalSinceReferenceDate
        let wholeSeconds = interval.rounded(.down)
        // Dates far outside the range a FILETIME holds are clamped before converting to an integer.
        guard wholeSeconds >= -Double(secondsFrom1601To2001) else {
            self.init(rawValue: 0)
            return
        }
        guard wholeSeconds < Double(Int64.max / ticksPerSecond - secondsFrom1601To2001) else {
            self.init(rawValue: UInt64(Int64.max))
            return
        }
        let ticks = (Int64(wholeSeconds) + secondsFrom1601To2001) * ticksPerSecond
            + Int64(((interval - wholeSeconds) * Double(ticksPerSecond)).rounded())
        self.init(rawValue: UInt64(ticks))
    }

    @inlinable
    public init(dataStream: inout DataStream) throws {
        self.dwLowDateTime = try dataStream.read(endianess: .littleEndian)
        self.dwHighDateTime = try dataStream.read(endianess: .littleEndian)
    }
    
    @inlinable
    public var rawValue: UInt64 {
        return (UInt64(dwHighDateTime) << 32) + UInt64(dwLowDateTime)
    }
    
    /// The time as a `Date`, to the 100-nanosecond tick where `Date` can hold it.
    @inlinable
    public var date: Date {
        // Whole seconds and the leftover ticks are converted separately, relative to Foundation's
        // 2001 reference date (which is what `Date` stores), so no precision is lost turning the
        // full tick count into a Double.
        let ticksPerSecond: UInt64 = 10_000_000
        let secondsFrom1601To2001: Int64 = 12_622_780_800
        let ticks = rawValue
        let seconds = Int64(ticks / ticksPerSecond) - secondsFrom1601To2001
        let fraction = Double(ticks % ticksPerSecond) / Double(ticksPerSecond)
        return Date(timeIntervalSinceReferenceDate: Double(seconds) + fraction)
    }
    
    /// Writes the time as two little-endian 32-bit integers, low then high.
    public func write(to dataStream: inout OutputDataStream) {
        dataStream.write(dwLowDateTime, endianess: .littleEndian)
        dataStream.write(dwHighDateTime, endianess: .littleEndian)
    }

    public var description: String {
        return String(rawValue)
    }
}
