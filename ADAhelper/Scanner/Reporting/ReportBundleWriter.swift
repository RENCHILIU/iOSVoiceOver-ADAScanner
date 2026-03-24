import UIKit

final class ReportBundleWriter {
    private let fileManager: FileManager
    private let baseDirectoryURL: URL
    private let reportFileNamer: ReportFileNamer
    private let jsonEncoder: JSONReportEncoder
    private let htmlRenderer: HTMLReportRenderer
    private let screenshotCapturer: ScreenshotCapturer

    init(
        fileManager: FileManager = .default,
        baseDirectoryURL: URL? = nil,
        reportFileNamer: ReportFileNamer = ReportFileNamer(),
        jsonEncoder: JSONReportEncoder = JSONReportEncoder(),
        htmlRenderer: HTMLReportRenderer = HTMLReportRenderer(),
        screenshotCapturer: ScreenshotCapturer = ScreenshotCapturer()
    ) {
        self.fileManager = fileManager
        self.baseDirectoryURL = baseDirectoryURL ?? Self.defaultBaseDirectory(fileManager: fileManager)
        self.reportFileNamer = reportFileNamer
        self.jsonEncoder = jsonEncoder
        self.htmlRenderer = htmlRenderer
        self.screenshotCapturer = screenshotCapturer
    }

    func write(session: ScanSession, sourceView: UIView? = nil, sourceWindow: UIWindow?) throws -> ScanReportBundle {
        try fileManager.createDirectory(at: baseDirectoryURL, withIntermediateDirectories: true)

        let directoryURL = baseDirectoryURL.appendingPathComponent(
            reportFileNamer.directoryName(for: session),
            isDirectory: true
        )
        try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)

        let jsonURL = directoryURL.appendingPathComponent("report.json")
        let htmlURL = directoryURL.appendingPathComponent("report.html")

        let jsonData = try jsonEncoder.encode(session: session)
        try jsonData.write(to: jsonURL)

        let htmlString = htmlRenderer.render(session: session)
        try Data(htmlString.utf8).write(to: htmlURL)

        let screenshotURL: URL?
        if let sourceView,
           let image = screenshotCapturer.capture(from: sourceView),
           let pngData = image.pngData() {
            let targetURL = directoryURL.appendingPathComponent("screenshot.png")
            try pngData.write(to: targetURL)
            screenshotURL = targetURL
        } else if let sourceWindow,
                  let image = screenshotCapturer.capture(from: sourceWindow),
           let pngData = image.pngData() {
            let targetURL = directoryURL.appendingPathComponent("screenshot.png")
            try pngData.write(to: targetURL)
            screenshotURL = targetURL
        } else {
            screenshotURL = nil
        }

        return ScanReportBundle(
            session: session,
            htmlURL: htmlURL,
            jsonURL: jsonURL,
            screenshotURL: screenshotURL,
            directoryURL: directoryURL
        )
    }

    func write(
        screen: CollectedScreen,
        issues: [Issue],
        sourceView: UIView? = nil,
        sourceWindow: UIWindow?
    ) throws -> ScanReportBundle {
        try write(
            session: ScanSession(screen: screen, issues: issues),
            sourceView: sourceView,
            sourceWindow: sourceWindow
        )
    }

    private static func defaultBaseDirectory(fileManager: FileManager) -> URL {
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        return documentsURL.appendingPathComponent("ADAReports", isDirectory: true)
    }
}
