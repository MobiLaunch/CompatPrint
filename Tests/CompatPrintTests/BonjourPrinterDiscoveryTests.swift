import XCTest
@testable import CompatPrint

final class BonjourPrinterDiscoveryTests: XCTestCase {
    func testRecognizesIPPAndSecureIPPServices() {
        let ipp = BonjourPrinterService.make(name: "Office Printer", type: "_ipp._tcp", domain: "local.")
        let ipps = BonjourPrinterService.make(name: "Secure Printer", type: "_ipps._tcp", domain: "local.")
        XCTAssertEqual(ipp?.protocolLabel, "IPP")
        XCTAssertEqual(ipps?.protocolLabel, "IPPS")
        XCTAssertFalse(ipp?.isSecure ?? true)
        XCTAssertTrue(ipps?.isSecure ?? false)
    }

    func testRejectsUnrelatedAndEmptyServices() {
        XCTAssertNil(BonjourPrinterService.make(name: "Web Server", type: "_http._tcp", domain: "local."))
        XCTAssertNil(BonjourPrinterService.make(name: "  ", type: "_ipp._tcp", domain: "local."))
    }
}
