//
//  LCID.swift
//  
//
//  Created by Hugh Bellamy on 06/10/2020.
//

import DataStream

/// [MS-DTYP] 2.3 Common Data Structures
/// This section contains common data structures that are defined in either C, C++, or ABNF.
/// [MS-DTYP] 2.3.6 LCID
/// A language code identifier structure is stored as a DWORD. The lower word contains the language
/// identifier, and the upper word contains both the sorting identifier (ID) and a reserved value. For
/// additional details about the structure and possible values, see [MS-LCID].
/// This type is declared as follows:
/// typedef DWORD LCID;
public struct LCID: Sendable {
    public var rawValue: UInt32

    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }

    @inlinable
    public init(dataStream: inout DataStream) throws {
        self.rawValue = try dataStream.read(endianess: .littleEndian)
    }

    /// The language identifier: the lower word.
    public var languageId: UInt16 {
        return UInt16(truncatingIfNeeded: rawValue)
    }

    /// The sort identifier: bits 16 to 19 ([MS-LCID] 2.1). The bits above it are reserved.
    public var sortId: UInt8 {
        return UInt8((rawValue >> 16) & 0xF)
    }
}
