import XCTest
@testable import FileOpenerPlugin

class FileOpenerTests: XCTestCase {
    func testResolveFileURLFromLocalPath() {
        let implementation = FileOpener()
        let url = implementation.resolveFileURL("/tmp/sample.pdf")

        XCTAssertNotNil(url)
        XCTAssertTrue(url?.isFileURL ?? false)
        XCTAssertEqual(url?.path, "/tmp/sample.pdf")
    }

    func testResolveFileURLFromFileScheme() {
        let implementation = FileOpener()
        let url = implementation.resolveFileURL("file:///tmp/my%20report.pdf")

        XCTAssertNotNil(url)
        XCTAssertTrue(url?.isFileURL ?? false)
        XCTAssertEqual(url?.path, "/tmp/my report.pdf")
    }

    func testResolveFileURLRejectsEmptyAndRemoteURLs() {
        let implementation = FileOpener()

        XCTAssertNil(implementation.resolveFileURL("   "))
        XCTAssertNil(implementation.resolveFileURL("https://example.com/file.pdf"))
    }

    func testResolveUTIFromMimeTypeAndExtension() {
        let implementation = FileOpener()
        let pdfURL = URL(fileURLWithPath: "/tmp/document.pdf")

        XCTAssertEqual(
            implementation.resolveUTI(contentType: "application/pdf", fileURL: pdfURL),
            "com.adobe.pdf"
        )
        XCTAssertEqual(
            implementation.resolveUTI(contentType: nil, fileURL: pdfURL),
            "com.adobe.pdf"
        )
    }

    func testOpenMissingFileReturnsFileNotFound() {
        let implementation = FileOpener()
        let expectation = XCTestExpectation(description: "Missing file should fail")
        let request = FileOpenerRequest(filePath: "/tmp/does-not-exist-\(UUID().uuidString).pdf")

        implementation.open(request: request, from: nil) { error in
            if case .fileNotFound = error {
                expectation.fulfill()
            } else {
                XCTFail("Expected .fileNotFound error, got: \(String(describing: error))")
            }
        }

        wait(for: [expectation], timeout: 2.0)
    }
}
