import XCTest

#if !canImport(ObjectiveC)
public func allTests() -> [XCTestCaseEntry] {
    return [
        testCase(EVENT_HEADERTests.allTests),
        testCase(FILETIMETests.allTests),
        testCase(SIDTests.allTests),
        testCase(SendableTests.allTests),
        testCase(SpecTests.allTests),
    ]
}
#endif
