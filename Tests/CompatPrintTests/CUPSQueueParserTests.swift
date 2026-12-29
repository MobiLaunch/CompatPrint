import XCTest
@testable import CompatPrint

final class CUPSQueueParserTests: XCTestCase {
    func testParsesEnabledAndDisabledQueues() {
        let output = """
        printer Office_Laser is idle. enabled since Mon Dec 28 10:00:00 2026
        printer Color_Inkjet disabled since Mon Dec 28 10:01:00 2026 -
        """
        let queues = CUPSQueueParser.parsePrinters(output)
        XCTAssertEqual(queues.count, 2)
        XCTAssertEqual(queues[0].name, "Office_Laser")
        XCTAssertTrue(queues[0].isAcceptingJobs)
        XCTAssertEqual(queues[1].name, "Color_Inkjet")
        XCTAssertFalse(queues[1].isAcceptingJobs)
    }

    func testIgnoresDefaultDestinationAndBlankOutput() {
        XCTAssertTrue(CUPSQueueParser.parsePrinters("").isEmpty)
        XCTAssertTrue(CUPSQueueParser.parsePrinters("system default destination: Office").isEmpty)
    }
}
