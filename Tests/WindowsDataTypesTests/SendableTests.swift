import XCTest
import WindowsDataTypes

/// Compiles only while `T` is `Sendable`.
private func requireSendable<T: Sendable>(_: T.Type) {}

final class SendableTests: XCTestCase {
    /// If a type below stops being `Sendable`, this file stops compiling.
    func testPublicTypesAreSendable() {
        requireSendable(ACCESS_MASK.self)
        requireSendable(EVENT_DESCRIPTOR.self)
        requireSendable(EVENT_HEADER.self)
        requireSendable(EVENT_HEADER.TimeUnion.self)
        requireSendable(EVENT_HEADER.TimeUnion.PublicSession.self)
        requireSendable(EVENT_HEADER_FLAG.self)
        requireSendable(EVENT_HEADER_PROPERTY.self)
        requireSendable(FILETIME.self)
        requireSendable(GUID.self)
        requireSendable(LARGE_INTEGER.self)
        requireSendable(LCID.self)
        requireSendable(LUID.self)
        requireSendable(MULTI_SZ.self)
        requireSendable(OBJECT_TYPE_LIST.self)
        requireSendable(OBJECT_TYPE_LIST.ACCESS.self)
        requireSendable(PLATFORM_ID.self)
        requireSendable(RPC_UNICODE_STRING.self)
        requireSendable(SERVER_INFO_100.self)
        requireSendable(SERVER_INFO_101.self)
        requireSendable(SID.self)
        requireSendable(SID_IDENTIFIER_AUTHORITY.self)
        requireSendable(SV_TYPE.self)
        requireSendable(SYSTEMTIME.self)
        requireSendable(UINT128.self)
        requireSendable(ULARGE_INTEGER.self)
        requireSendable(WindowsDataTypesError.self)
    }

    static var allTests = [
        ("testPublicTypesAreSendable", testPublicTypesAreSendable),
    ]
}
