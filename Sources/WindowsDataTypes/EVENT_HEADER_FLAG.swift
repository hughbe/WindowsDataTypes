//
//  EVENT_HEADER_FLAG.swift
//  
//
//  Created by Hugh Bellamy on 06/10/2020.
//

/// A set of flags: a value can have more than one.
public struct EVENT_HEADER_FLAG: OptionSet, Hashable, Sendable {
    public let rawValue: UInt16

    public init(rawValue: UInt16) {
        self.rawValue = rawValue
    }

    /// EVENT_HEADER_FLAG_EXTENDED_INFO The ExtendedData member of the event record contains data.
    public static let extendedInfo = EVENT_HEADER_FLAG(rawValue: 0x0001)
    
    /// EVENT_HEADER_FLAG_PRIVATE_SESSION The event was logged to a private session.
    public static let privateSession = EVENT_HEADER_FLAG(rawValue: 0x0002)
    
    /// EVENT_HEADER_FLAG_STRING_ONLY The event data is a null-terminated Unicode string.
    public static let stringOnly = EVENT_HEADER_FLAG(rawValue: 0x0004)
    
    /// EVENT_HEADER_FLAG_TRACE_MESSAGE The provider used an implementation-specific trace message
    /// function to log the event. Typically indicates that the event
    /// was written by the Windows software trace preprocessor.
    public static let traceMessage = EVENT_HEADER_FLAG(rawValue: 0x0008)
    
    /// EVENT_HEADER_FLAG_NO_CPUTIME Indicates that elapsed execution time was not recorded; the
    /// ProcessorTime member can be used to determine the
    /// elapsed execution time.
    public static let noCPUTime = EVENT_HEADER_FLAG(rawValue: 0x0010)
    
    /// EVENT_HEADER_FLAG_32_BIT_HEADER Indicates that the provider was running on a 32-bit computer
    /// or in a WOW64 session.
    public static let thirtyTwoBitHeader = EVENT_HEADER_FLAG(rawValue: 0x0020)
    
    /// EVENT_HEADER_FLAG_64_BIT_HEADER Indicates that the provider was running on a 64-bit computer.
    public static let sixtyFourBitHeader = EVENT_HEADER_FLAG(rawValue: 0x0040)
    
    /// EVENT_HEADER_FLAG_DECODE_GUID Indicates that the ProviderId member of the event record is a
    /// decode GUID rather than a control GUID.<2>
    public static let decodeGUID = EVENT_HEADER_FLAG(rawValue: 0x0080)
    
    /// EVENT_HEADER_FLAG_CLASSIC_HEADER Indicates that provider used a trace event function to log the event.
    public static let classicHeader = EVENT_HEADER_FLAG(rawValue: 0x0100)
    
    /// EVENT_HEADER_FLAG_PROCESSOR_INDEX If this flag is set, the identifier for the CPU that logged the event
    /// MUST be accessed using the ProcessorIndex member of the BufferContext member of the event record.
    /// If this flag is not set, the identifier for the CPU that logged the event MUST be read from the ProcessorNumber
    /// member of the BufferContext member of the event record.<3>
    public static let processorIndex = EVENT_HEADER_FLAG(rawValue: 0x0200)
}
