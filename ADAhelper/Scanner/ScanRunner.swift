import UIKit

final class ScanRunner {
    private let screenContextResolver: ScreenContextResolver
    private let viewTreeCollector: ViewTreeCollector
    private let ruleEngine: RuleEngine
    private let reportBundleWriter: ReportBundleWriter

    init(
        screenContextResolver: ScreenContextResolver = ScreenContextResolver(),
        viewTreeCollector: ViewTreeCollector = ViewTreeCollector(),
        ruleEngine: RuleEngine = .v1,
        reportBundleWriter: ReportBundleWriter = ReportBundleWriter()
    ) {
        self.screenContextResolver = screenContextResolver
        self.viewTreeCollector = viewTreeCollector
        self.ruleEngine = ruleEngine
        self.reportBundleWriter = reportBundleWriter
    }

    func run(on viewController: UIViewController) throws -> ScanReportBundle {
        viewController.loadViewIfNeeded()
        viewController.view.layoutIfNeeded()

        let screenName = screenContextResolver.screenName(for: viewController)
        let collectedScreen = viewTreeCollector.collect(from: viewController.view, screenName: screenName)
        let issues = ruleEngine.evaluate(screen: collectedScreen)

        return try reportBundleWriter.write(
            screen: collectedScreen,
            issues: issues,
            sourceView: viewController.view,
            sourceWindow: screenContextResolver.sourceWindow(for: viewController)
        )
    }
}
