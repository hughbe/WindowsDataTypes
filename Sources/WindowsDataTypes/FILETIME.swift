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
    
    public var description: String {
        return String(rawValue)
    }
}
