//
//  EVENT_HEADER_PROPERTY.swift
//  
//
//  Created by Hugh Bellamy on 06/10/2020.
//

/// A set of flags: a value can have more than one.
public struct EVENT_HEADER_PROPERTY: OptionSet, Hashable, Sendable {
    public let rawValue: UInt16

    public init(rawValue: UInt16) {
        self.rawValue = rawValue
    }

    /// EVENT_HEADER_PROPERTY_XML Indicates that you need a manifest to parse the event data.
    public static let xml = EVENT_HEADER_PROPERTY(rawValue: 0x0001)
    
    /// EVENT_HEADER_PROPERTY_FORWARDED_XML Indicates that the event data contains within itself a fully
    /// rendered XML description of the data, so you do not need a manifest to parse the event data.
    public static let forwardedXml = EVENT_HEADER_PROPERTY(rawValue: 0x0002)
    
    /// EVENT_HEADER_PROPERTY_LEGACY_EVENTLOG Indicates that you need a WMI MOF class to parse the
    /// event data.
    public static let legacyEventLog = EVENT_HEADER_PROPERTY(rawValue: 0x0004)
}
