# ``WindowsDataTypes``

Swift types for the Windows data types defined in [MS-DTYP], read from binary data.

## Overview

Windows file formats and protocols store values in the data types that [MS-DTYP](https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-dtyp/) defines: `FILETIME` timestamps, `GUID`s, security identifiers and so on. Each type here reads itself from a `DataStream`, throwing instead of reading past the end of the data, and converts to the natural Swift value where there is one.

```swift
var stream = DataStream(data)
let created = try FILETIME(dataStream: &stream)
print(created.date)                         // a Date

let id = try GUID(dataStream: &stream, endianess: .littleEndian)
print(id)                                   // 00020D0B-0000-0000-C000-000000000046
```

Every type is `Sendable`.

## Topics

### Dates and times

- ``FILETIME``
- ``SYSTEMTIME``

### Identifiers

- ``GUID``
- ``LUID``
- ``LCID``
- ``UINT128``

### Security

- ``SID``
- ``SID_IDENTIFIER_AUTHORITY``
- ``ACCESS_MASK``
- ``OBJECT_TYPE_LIST``

### Strings

- ``MULTI_SZ``
- ``RPC_UNICODE_STRING``

### Large integers

- ``LARGE_INTEGER``
- ``ULARGE_INTEGER``

### Event tracing

- ``EVENT_HEADER``
- ``EVENT_HEADER_FLAG``
- ``EVENT_HEADER_PROPERTY``
- ``EVENT_DESCRIPTOR``

### Server information

- ``SERVER_INFO_100``
- ``SERVER_INFO_101``
- ``PLATFORM_ID``
- ``SV_TYPE``

### Integer type names

- ``BYTE``
- ``WORD``
- ``INT``
- ``UINT``
- ``LONG``
- ``ULONG``
- ``LONG32``
- ``ULONG32``
- ``LONG64``
- ``ULONG64``
- ``LONGLONG``
- ``ULONGLONG``
- ``LONG_PTR``
- ``ULONG_PTR``
- ``HRESULT``

### Errors

- ``WindowsDataTypesError``
