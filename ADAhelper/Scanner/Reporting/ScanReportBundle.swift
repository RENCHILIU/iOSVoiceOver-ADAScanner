import Foundation

struct ScanReportBundle {
    let session: ScanSession
    let htmlURL: URL
    let jsonURL: URL
    let screenshotURL: URL?
    let directoryURL: URL
}
