# ADA Debug Toolkit Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a `Debug`-only UIKit demo app that can scan the current screen for high-confidence accessibility defects and export HTML, JSON, and screenshot artifacts for QE.

**Architecture:** The app is a small UIKit demo shell with intentionally broken fixture screens plus an embedded scanner. The scanner is split into independent units for screen collection, rule evaluation, report generation, and debug UI so the same engine can later be reused in a real app or test harness.

**Tech Stack:** Swift, UIKit, XcodeGen, XCTest, XCUITest, Foundation, WebKit, UIGraphicsImageRenderer

---

## File Structure

### Project and tooling

- Create: `project.yml`
- Create: `.gitignore`
- Create: `ADAhelper/Info.plist`
- Create: `ADAhelperTests/Info.plist`
- Create: `ADAhelperUITests/Info.plist`

### App shell and demo fixtures

- Create: `ADAhelper/App/AppDelegate.swift`
- Create: `ADAhelper/App/SceneDelegate.swift`
- Create: `ADAhelper/App/RootNavigationController.swift`
- Create: `ADAhelper/Demo/DemoCatalogViewController.swift`
- Create: `ADAhelper/Demo/DemoScreen.swift`
- Create: `ADAhelper/Demo/Screens/BrokenButtonsViewController.swift`
- Create: `ADAhelper/Demo/Screens/BrokenFormViewController.swift`
- Create: `ADAhelper/Demo/Screens/DynamicTypeStressViewController.swift`
- Create: `ADAhelper/Demo/Screens/HealthyBaselineViewController.swift`

### Debug toolkit UI

- Create: `ADAhelper/Debug/ADAToolkitHomeViewController.swift`
- Create: `ADAhelper/Debug/ScanSummaryViewController.swift`
- Create: `ADAhelper/Debug/IssueListDataSource.swift`
- Create: `ADAhelper/Debug/ReportPreviewViewController.swift`
- Create: `ADAhelper/Debug/ScanFlowCoordinator.swift`

### Scanner models and collection

- Create: `ADAhelper/Scanner/Models/CollectedElement.swift`
- Create: `ADAhelper/Scanner/Models/CollectedScreen.swift`
- Create: `ADAhelper/Scanner/Models/Issue.swift`
- Create: `ADAhelper/Scanner/Models/ScanSession.swift`
- Create: `ADAhelper/Scanner/Models/ScanSummary.swift`
- Create: `ADAhelper/Scanner/Collector/ScreenContextResolver.swift`
- Create: `ADAhelper/Scanner/Collector/ViewTreeCollector.swift`
- Create: `ADAhelper/Scanner/Collector/VisibilityEvaluator.swift`
- Create: `ADAhelper/Scanner/Collector/ElementPathBuilder.swift`

### Rule engine

- Create: `ADAhelper/Scanner/Rules/AccessibilityRule.swift`
- Create: `ADAhelper/Scanner/Rules/RuleEngine.swift`
- Create: `ADAhelper/Scanner/Rules/RuleHelpers.swift`
- Create: `ADAhelper/Scanner/Rules/DiscoverabilityRules.swift`
- Create: `ADAhelper/Scanner/Rules/SemanticsRules.swift`
- Create: `ADAhelper/Scanner/Rules/InteractionRules.swift`
- Create: `ADAhelper/Scanner/Rules/TextLayoutRules.swift`
- Create: `ADAhelper/Scanner/Rules/ContentQualityRules.swift`

### Reporting

- Create: `ADAhelper/Scanner/Reporting/ScanReportBundle.swift`
- Create: `ADAhelper/Scanner/Reporting/ReportBundleWriter.swift`
- Create: `ADAhelper/Scanner/Reporting/HTMLReportRenderer.swift`
- Create: `ADAhelper/Scanner/Reporting/JSONReportEncoder.swift`
- Create: `ADAhelper/Scanner/Reporting/ScreenshotCapturer.swift`
- Create: `ADAhelper/Scanner/Reporting/ReportFileNamer.swift`

### Scan orchestration

- Create: `ADAhelper/Scanner/ScanRunner.swift`

### Tests

- Create: `ADAhelperTests/Support/TestViewFactory.swift`
- Create: `ADAhelperTests/Support/CollectedElementFactory.swift`
- Create: `ADAhelperTests/Support/ScanSessionFixture.swift`
- Create: `ADAhelperTests/App/DemoCatalogViewControllerTests.swift`
- Create: `ADAhelperTests/Scanner/ViewTreeCollectorTests.swift`
- Create: `ADAhelperTests/Scanner/DiscoverabilityRulesTests.swift`
- Create: `ADAhelperTests/Scanner/SemanticsRulesTests.swift`
- Create: `ADAhelperTests/Scanner/InteractionRulesTests.swift`
- Create: `ADAhelperTests/Scanner/TextLayoutRulesTests.swift`
- Create: `ADAhelperTests/Scanner/ContentQualityRulesTests.swift`
- Create: `ADAhelperTests/Scanner/ReportEncodingTests.swift`
- Create: `ADAhelperUITests/AppLaunchUITests.swift`
- Create: `ADAhelperUITests/ScanFlowUITests.swift`

## Chunk 1: Project Scaffold and Demo Shell

### Task 1: Bootstrap the Xcode Project

**Files:**
- Create: `project.yml`
- Create: `.gitignore`
- Create: `ADAhelper/Info.plist`
- Create: `ADAhelperTests/Info.plist`
- Create: `ADAhelperUITests/Info.plist`
- Create: `ADAhelper/App/AppDelegate.swift`
- Create: `ADAhelper/App/SceneDelegate.swift`
- Create: `ADAhelper/App/RootNavigationController.swift`
- Create: `ADAhelper/Demo/DemoCatalogViewController.swift`
- Create: `ADAhelper/Demo/DemoScreen.swift`
- Test: `ADAhelperUITests/AppLaunchUITests.swift`

- [ ] **Step 1: Verify the local iOS toolchain and project generator**

Run:
```bash
xcodebuild -version
xcodegen --version
```

Expected:
- `xcodebuild` prints an Xcode version
- `xcodegen` prints a version string

If `xcodegen` is missing, install it before continuing:
```bash
brew install xcodegen
```

- [ ] **Step 2: Write the project generator config and ignore rules**

Create `project.yml` with app, unit-test, and UI-test targets:
```yaml
name: ADAhelper
options:
  bundleIdPrefix: com.adahelper
targets:
  ADAhelper:
    type: application
    platform: iOS
    sources:
      - ADAhelper
    info:
      path: ADAhelper/Info.plist
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: com.adahelper.demo
        SWIFT_VERSION: 5.10
  ADAhelperTests:
    type: bundle.unit-test
    platform: iOS
    sources:
      - ADAhelperTests
    info:
      path: ADAhelperTests/Info.plist
    dependencies:
      - target: ADAhelper
  ADAhelperUITests:
    type: bundle.ui-testing
    platform: iOS
    sources:
      - ADAhelperUITests
    info:
      path: ADAhelperUITests/Info.plist
    dependencies:
      - target: ADAhelper
```

Create `.gitignore`:
```gitignore
build/
DerivedData/
*.xcodeproj/project.xcworkspace/xcuserdata/
*.xcuserstate
```

- [ ] **Step 3: Generate the Xcode project and verify the files exist**

Run:
```bash
xcodegen generate
ls ADAhelper.xcodeproj
```

Expected:
- `Generated project at .../ADAhelper.xcodeproj`
- `project.pbxproj` appears in the listing

- [ ] **Step 4: Write the failing app launch UI test**

Create `ADAhelperUITests/AppLaunchUITests.swift`:
```swift
import XCTest

final class AppLaunchUITests: XCTestCase {
    func testLaunchShowsDemoCatalogTitle() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.navigationBars["Demo Screens"].waitForExistence(timeout: 2))
    }
}
```

- [ ] **Step 5: Run the UI test to verify it fails before the app shell exists**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperUITests/AppLaunchUITests/testLaunchShowsDemoCatalogTitle
```

Expected:
- `** TEST FAILED **`
- either a compile error from the missing app shell or a failed UI assertion because the title is absent

- [ ] **Step 6: Implement the minimum app shell to satisfy the launch test**

Create the app entry files with a navigation controller rooted in `DemoCatalogViewController`:
```swift
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = RootNavigationController(rootViewController: DemoCatalogViewController())
        window.makeKeyAndVisible()
        self.window = window
    }
}
```

Set the catalog title and seed one placeholder row:
```swift
final class DemoCatalogViewController: UITableViewController {
    private let screens: [DemoScreen] = [.healthyBaseline]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Demo Screens"
    }
}
```

- [ ] **Step 7: Re-run the UI test to verify the shell boots correctly**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperUITests/AppLaunchUITests/testLaunchShowsDemoCatalogTitle
```

Expected:
- `** TEST SUCCEEDED **`

- [ ] **Step 8: Commit the scaffold**

Run:
```bash
git add .gitignore project.yml ADAhelper ADAhelperTests ADAhelperUITests ADAhelper.xcodeproj
git commit -m "feat: scaffold ADAhelper demo app"
```

### Task 2: Build the Demo Catalog and Fixture Screens

**Files:**
- Modify: `ADAhelper/Demo/DemoCatalogViewController.swift`
- Modify: `ADAhelper/Demo/DemoScreen.swift`
- Create: `ADAhelper/Demo/Screens/BrokenButtonsViewController.swift`
- Create: `ADAhelper/Demo/Screens/BrokenFormViewController.swift`
- Create: `ADAhelper/Demo/Screens/DynamicTypeStressViewController.swift`
- Create: `ADAhelper/Demo/Screens/HealthyBaselineViewController.swift`
- Test: `ADAhelperTests/App/DemoCatalogViewControllerTests.swift`

- [ ] **Step 1: Write the failing catalog unit test**

Create `ADAhelperTests/App/DemoCatalogViewControllerTests.swift`:
```swift
import XCTest
@testable import ADAhelper

final class DemoCatalogViewControllerTests: XCTestCase {
    func testCatalogContainsFourFixtureScreens() {
        let controller = DemoCatalogViewController()
        controller.loadViewIfNeeded()
        XCTAssertEqual(controller.tableView(controller.tableView, numberOfRowsInSection: 0), 4)
    }
}
```

- [ ] **Step 2: Run the catalog test to verify it fails**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperTests/DemoCatalogViewControllerTests/testCatalogContainsFourFixtureScreens
```

Expected:
- `** TEST FAILED **`
- row count is `1` instead of `4`

- [ ] **Step 3: Implement the screen registry and demo controllers**

Expand `DemoScreen.swift`:
```swift
enum DemoScreen: CaseIterable {
    case brokenButtons
    case brokenForm
    case dynamicTypeStress
    case healthyBaseline

    var title: String { ... }
    func makeViewController() -> UIViewController { ... }
}
```

Back each case with a focused fixture screen:
```swift
final class BrokenButtonsViewController: UIViewController {}
final class BrokenFormViewController: UIViewController {}
final class DynamicTypeStressViewController: UIViewController {}
final class HealthyBaselineViewController: UIViewController {}
```

- [ ] **Step 4: Re-run the catalog test to verify the four-screen registry**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperTests/DemoCatalogViewControllerTests/testCatalogContainsFourFixtureScreens
```

Expected:
- `** TEST SUCCEEDED **`

- [ ] **Step 5: Add representative UIKit controls to each fixture screen**

Seed intentional defects:
```swift
// BrokenButtonsViewController
let iconButton = UIButton(type: .system)
iconButton.setImage(UIImage(systemName: "star"), for: .normal)
iconButton.accessibilityLabel = nil

// BrokenFormViewController
let emailField = UITextField()
emailField.placeholder = "Email"
emailField.accessibilityLabel = nil
```

Seed a mostly healthy baseline:
```swift
let saveButton = UIButton(type: .system)
saveButton.setTitle("Save profile", for: .normal)
saveButton.accessibilityIdentifier = "healthy.save"
```

- [ ] **Step 6: Commit the demo fixtures**

Run:
```bash
git add ADAhelper/Demo ADAhelperTests/App
git commit -m "feat: add UIKit accessibility fixture screens"
```

### Task 3: Add the Debug Toolkit Entry Shell

**Files:**
- Modify: `ADAhelper/App/RootNavigationController.swift`
- Create: `ADAhelper/Debug/ADAToolkitHomeViewController.swift`
- Create: `ADAhelper/Debug/ScanSummaryViewController.swift`
- Create: `ADAhelper/Debug/IssueListDataSource.swift`
- Create: `ADAhelper/Debug/ReportPreviewViewController.swift`
- Create: `ADAhelper/Debug/ScanFlowCoordinator.swift`
- Modify: `ADAhelper/Demo/DemoCatalogViewController.swift`
- Test: `ADAhelperUITests/ScanFlowUITests.swift`

- [ ] **Step 1: Write the failing UI test for opening the toolkit**

Create `ADAhelperUITests/ScanFlowUITests.swift`:
```swift
import XCTest

final class ScanFlowUITests: XCTestCase {
    func testToolkitButtonOpensScannerHome() {
        let app = XCUIApplication()
        app.launch()
        app.buttons["ADA Toolkit"].tap()
        XCTAssertTrue(app.navigationBars["ADA Toolkit"].waitForExistence(timeout: 2))
    }
}
```

- [ ] **Step 2: Run the new UI test to verify the button does not exist yet**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperUITests/ScanFlowUITests/testToolkitButtonOpensScannerHome
```

Expected:
- `** TEST FAILED **`
- no button with identifier `ADA Toolkit`

- [ ] **Step 3: Implement the minimum debug entry flow**

Install the debug entry from `RootNavigationController` so every pushed demo screen gets the same button:
```swift
final class RootNavigationController: UINavigationController, UINavigationControllerDelegate {
    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
    }

    func navigationController(
        _ navigationController: UINavigationController,
        willShow viewController: UIViewController,
        animated: Bool
    ) {
        #if DEBUG
        viewController.navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "ADA Toolkit",
            style: .plain,
            target: self,
            action: #selector(openToolkit)
        )
        #endif
    }
}
```

Present the toolkit modally and retain the source controller in `ScanFlowCoordinator`:
```swift
final class ScanFlowCoordinator {
    private weak var sourceViewController: UIViewController?

    func presentToolkit(from sourceViewController: UIViewController) {
        self.sourceViewController = sourceViewController
        let toolkit = ADAToolkitHomeViewController(coordinator: self)
        sourceViewController.present(UINavigationController(rootViewController: toolkit), animated: true)
    }
}
```

- [ ] **Step 4: Re-run the toolkit-opening UI test**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperUITests/ScanFlowUITests/testToolkitButtonOpensScannerHome
```

Expected:
- `** TEST SUCCEEDED **`

- [ ] **Step 5: Commit the debug shell**

Run:
```bash
git add ADAhelper/Demo ADAhelper/Debug ADAhelperUITests/ScanFlowUITests.swift
git commit -m "feat: add ADA toolkit debug shell"
```

## Chunk 2: Scanner Engine and Rules

### Task 4: Implement the Scan Models and View Tree Collector

**Files:**
- Create: `ADAhelper/Scanner/Models/CollectedElement.swift`
- Create: `ADAhelper/Scanner/Models/CollectedScreen.swift`
- Create: `ADAhelper/Scanner/Models/Issue.swift`
- Create: `ADAhelper/Scanner/Models/ScanSession.swift`
- Create: `ADAhelper/Scanner/Models/ScanSummary.swift`
- Create: `ADAhelper/Scanner/Collector/ScreenContextResolver.swift`
- Create: `ADAhelper/Scanner/Collector/ViewTreeCollector.swift`
- Create: `ADAhelper/Scanner/Collector/VisibilityEvaluator.swift`
- Create: `ADAhelper/Scanner/Collector/ElementPathBuilder.swift`
- Create: `ADAhelperTests/Support/TestViewFactory.swift`
- Test: `ADAhelperTests/Scanner/ViewTreeCollectorTests.swift`

- [ ] **Step 1: Write the failing collector unit tests**

Create `ADAhelperTests/Scanner/ViewTreeCollectorTests.swift`:
```swift
import XCTest
@testable import ADAhelper

final class ViewTreeCollectorTests: XCTestCase {
    func testCollectorCapturesInteractiveElementAccessibilityFields() {
        let root = TestViewFactory.makeViewTreeWithIconButton()
        let collector = ViewTreeCollector()

        let screen = collector.collect(from: root, screenName: "Fixture")

        XCTAssertEqual(screen.elements.count, 2)
        XCTAssertEqual(screen.elements.last?.accessibilityLabel, nil)
        XCTAssertEqual(screen.elements.last?.isAccessibilityElement, true)
    }
}
```

- [ ] **Step 2: Run the collector tests to verify they fail**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperTests/ViewTreeCollectorTests/testCollectorCapturesInteractiveElementAccessibilityFields
```

Expected:
- `** TEST FAILED **`
- types like `ViewTreeCollector` are missing

- [ ] **Step 3: Implement the collection models and deterministic path building**

Create focused model types:
```swift
struct CollectedElement: Codable, Equatable {
    let elementId: String
    let path: String
    let className: String
    let accessibilityLabel: String?
    let accessibilityTraitsRawValue: UInt64
    let frameInScreen: CGRect
    let isAccessibilityElement: Bool
}
```

Add path generation that stays stable within one scan:
```swift
struct ElementPathBuilder {
    func path(for view: UIView, indexPath: [Int]) -> String {
        "\(type(of: view))[\(indexPath.map(String.init).joined(separator: "."))]"
    }
}
```

- [ ] **Step 4: Implement the collector and visibility evaluator**

Core traversal:
```swift
final class ViewTreeCollector {
    func collect(from rootView: UIView, screenName: String) -> CollectedScreen {
        let elements = collectSubviews(of: rootView, ancestry: [0])
        return CollectedScreen(screenName: screenName, elements: elements)
    }
}
```

Keep visibility logic in `VisibilityEvaluator` so it can be unit-tested without the collector.

- [ ] **Step 5: Re-run the collector test**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperTests/ViewTreeCollectorTests/testCollectorCapturesInteractiveElementAccessibilityFields
```

Expected:
- `** TEST SUCCEEDED **`

- [ ] **Step 6: Commit the collector**

Run:
```bash
git add ADAhelper/Scanner/Models ADAhelper/Scanner/Collector ADAhelperTests/Support ADAhelperTests/Scanner/ViewTreeCollectorTests.swift
git commit -m "feat: add scan models and view tree collector"
```

### Task 5: Implement the Rule Engine and Discoverability/Semantics Rules

**Files:**
- Create: `ADAhelper/Scanner/Rules/AccessibilityRule.swift`
- Create: `ADAhelper/Scanner/Rules/RuleEngine.swift`
- Create: `ADAhelper/Scanner/Rules/RuleHelpers.swift`
- Create: `ADAhelper/Scanner/Rules/DiscoverabilityRules.swift`
- Create: `ADAhelper/Scanner/Rules/SemanticsRules.swift`
- Create: `ADAhelperTests/Support/CollectedElementFactory.swift`
- Test: `ADAhelperTests/Scanner/DiscoverabilityRulesTests.swift`
- Test: `ADAhelperTests/Scanner/SemanticsRulesTests.swift`

- [ ] **Step 1: Write the failing discoverability and semantics tests**

Create `ADAhelperTests/Scanner/DiscoverabilityRulesTests.swift`:
```swift
func testInteractiveMissingLabelRuleFlagsUnnamedButton() {
    let element = CollectedElementFactory.button(label: nil, isAccessibilityElement: true)
    let issues = DiscoverabilityRules.interactiveMissingLabel.evaluate(elements: [element])
    XCTAssertEqual(issues.map(\\.ruleId), ["interactive_missing_label"])
}
```

Create `ADAhelperTests/Scanner/SemanticsRulesTests.swift`:
```swift
func testDuplicateSiblingLabelsFlagsRepeatedButtons() {
    let elements = CollectedElementFactory.siblingButtons(labels: ["Edit", "Edit"])
    let issues = SemanticsRules.duplicateSiblingLabels.evaluate(elements: elements)
    XCTAssertEqual(issues.count, 2)
}
```

- [ ] **Step 2: Run the two test files and verify they fail**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperTests/DiscoverabilityRulesTests \
  -only-testing:ADAhelperTests/SemanticsRulesTests
```

Expected:
- `** TEST FAILED **`
- rule types are undefined

- [ ] **Step 3: Implement the rule protocol and engine**

Define a tiny protocol:
```swift
protocol AccessibilityRule {
    var ruleId: String { get }
    func evaluate(screen: CollectedScreen) -> [Issue]
}
```

Define orchestration:
```swift
struct RuleEngine {
    let rules: [AccessibilityRule]

    func evaluate(screen: CollectedScreen) -> [Issue] {
        rules.flatMap { $0.evaluate(screen: screen) }
    }
}
```

- [ ] **Step 4: Implement the discoverability and semantics rule families**

Cover these `V1` rules first:
```swift
interactive_missing_accessibility_element
interactive_missing_label
visible_content_not_exposed
conflicting_traits
parent_child_accessibility_conflict
duplicate_sibling_labels
```

Keep helper logic in `RuleHelpers.swift`:
```swift
enum RuleHelpers {
    static func isInteractive(_ element: CollectedElement) -> Bool { ... }
    static func normalizedLabel(_ value: String?) -> String? { ... }
}
```

- [ ] **Step 5: Re-run the rule tests**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperTests/DiscoverabilityRulesTests \
  -only-testing:ADAhelperTests/SemanticsRulesTests
```

Expected:
- `** TEST SUCCEEDED **`

- [ ] **Step 6: Commit the rule engine foundation**

Run:
```bash
git add ADAhelper/Scanner/Rules ADAhelperTests/Support/CollectedElementFactory.swift ADAhelperTests/Scanner/DiscoverabilityRulesTests.swift ADAhelperTests/Scanner/SemanticsRulesTests.swift
git commit -m "feat: add rule engine and semantic rules"
```

### Task 6: Implement Interaction, Text/Layout, and Content Quality Rules

**Files:**
- Create: `ADAhelper/Scanner/Rules/InteractionRules.swift`
- Create: `ADAhelper/Scanner/Rules/TextLayoutRules.swift`
- Create: `ADAhelper/Scanner/Rules/ContentQualityRules.swift`
- Test: `ADAhelperTests/Scanner/InteractionRulesTests.swift`
- Test: `ADAhelperTests/Scanner/TextLayoutRulesTests.swift`
- Test: `ADAhelperTests/Scanner/ContentQualityRulesTests.swift`

- [ ] **Step 1: Write the failing tests for the remaining rule families**

Representative tests:
```swift
func testTapTargetTooSmallFlagsControlBelow44Points() { ... }
func testTextClippedFlagsTruncatedLabelFrame() { ... }
func testPlaceholderAsOnlyLabelFlagsTextField() { ... }
```

- [ ] **Step 2: Run the new rule-family tests to verify they fail**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperTests/InteractionRulesTests \
  -only-testing:ADAhelperTests/TextLayoutRulesTests \
  -only-testing:ADAhelperTests/ContentQualityRulesTests
```

Expected:
- `** TEST FAILED **`

- [ ] **Step 3: Implement the remaining `V1` rules with explicit severities**

Add:
```swift
tap_target_too_small
offscreen_or_invalid_frame
covered_or_obscured_interaction
text_clipped
dynamic_type_risk
overlapping_content_risk
empty_or_whitespace_label
generic_label
placeholder_as_only_label
missing_state_description
```

Keep file boundaries by rule family instead of one giant rules file.

- [ ] **Step 4: Re-run the three rule-family test files**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperTests/InteractionRulesTests \
  -only-testing:ADAhelperTests/TextLayoutRulesTests \
  -only-testing:ADAhelperTests/ContentQualityRulesTests
```

Expected:
- `** TEST SUCCEEDED **`

- [ ] **Step 5: Commit the remaining rules**

Run:
```bash
git add ADAhelper/Scanner/Rules ADAhelperTests/Scanner/InteractionRulesTests.swift ADAhelperTests/Scanner/TextLayoutRulesTests.swift ADAhelperTests/Scanner/ContentQualityRulesTests.swift
git commit -m "feat: add remaining accessibility rule families"
```

## Chunk 3: Reports, Integration, and Verification

### Task 7: Build Report Encoding and Screenshot Artifacts

**Files:**
- Create: `ADAhelper/Scanner/Reporting/ScanReportBundle.swift`
- Create: `ADAhelper/Scanner/Reporting/ReportBundleWriter.swift`
- Create: `ADAhelper/Scanner/Reporting/HTMLReportRenderer.swift`
- Create: `ADAhelper/Scanner/Reporting/JSONReportEncoder.swift`
- Create: `ADAhelper/Scanner/Reporting/ScreenshotCapturer.swift`
- Create: `ADAhelper/Scanner/Reporting/ReportFileNamer.swift`
- Create: `ADAhelperTests/Support/ScanSessionFixture.swift`
- Test: `ADAhelperTests/Scanner/ReportEncodingTests.swift`

- [ ] **Step 1: Write the failing report tests**

Create `ADAhelperTests/Scanner/ReportEncodingTests.swift`:
```swift
func testJSONEncoderIncludesSessionSummaryAndIssues() throws {
    let session = ScanSession.fixture(issueCount: 2)
    let data = try JSONReportEncoder().encode(session: session)
    let json = try XCTUnwrap(String(data: data, encoding: .utf8))
    XCTAssertTrue(json.contains("\"issues\""))
    XCTAssertTrue(json.contains("\"summary\""))
}

func testHTMLRendererPrintsSeverityCardsAndIssueRows() {
    let html = HTMLReportRenderer().render(session: .fixture(issueCount: 2))
    XCTAssertTrue(html.contains("High"))
    XCTAssertTrue(html.contains("interactive_missing_label"))
}
```

- [ ] **Step 2: Run the report tests to verify they fail**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperTests/ReportEncodingTests
```

Expected:
- `** TEST FAILED **`

- [ ] **Step 3: Implement JSON, HTML, and screenshot writers**

Encode stable top-level keys:
```swift
struct JSONReportEncoder {
    func encode(session: ScanSession) throws -> Data { ... }
}
```

Represent output artifacts with a focused bundle type:
```swift
struct ScanReportBundle {
    let session: ScanSession
    let htmlURL: URL
    let jsonURL: URL
    let screenshotURL: URL?
    let directoryURL: URL
}
```

Render self-contained HTML:
```swift
struct HTMLReportRenderer {
    func render(session: ScanSession) -> String { ... }
}
```

Capture the current window:
```swift
final class ScreenshotCapturer {
    func capture(from window: UIWindow) -> UIImage? { ... }
}
```

- [ ] **Step 4: Implement bundle writing into `Documents/ADAReports/`**

Use a predictable bundle layout:
```swift
Documents/ADAReports/<timestamp>-<screen-name>/
  report.json
  report.html
  screenshot.png
```

- [ ] **Step 5: Re-run the report test file**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperTests/ReportEncodingTests
```

Expected:
- `** TEST SUCCEEDED **`

- [ ] **Step 6: Commit the reporting layer**

Run:
```bash
git add ADAhelper/Scanner/Reporting ADAhelperTests/Scanner/ReportEncodingTests.swift
git commit -m "feat: add HTML JSON and screenshot reporting"
```

### Task 8: Wire the End-to-End Scan Flow Through the Debug UI

**Files:**
- Create: `ADAhelper/Scanner/ScanRunner.swift`
- Modify: `ADAhelper/Debug/ADAToolkitHomeViewController.swift`
- Modify: `ADAhelper/Debug/ScanSummaryViewController.swift`
- Modify: `ADAhelper/Debug/IssueListDataSource.swift`
- Modify: `ADAhelper/Debug/ReportPreviewViewController.swift`
- Modify: `ADAhelper/Debug/ScanFlowCoordinator.swift`
- Modify: `ADAhelperUITests/ScanFlowUITests.swift`

- [ ] **Step 1: Expand the UI test to cover scanning a broken fixture**

Add:
```swift
func testScanningBrokenButtonsShowsIssueSummary() {
    let app = XCUIApplication()
    app.launch()
    app.tables.staticTexts["Broken Buttons"].tap()
    app.buttons["ADA Toolkit"].tap()
    app.buttons["Scan Current Screen"].tap()
    XCTAssertTrue(app.staticTexts["Issues Found"].waitForExistence(timeout: 3))
}
```

- [ ] **Step 2: Run the scan-flow UI test to verify it fails**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperUITests/ScanFlowUITests/testScanningBrokenButtonsShowsIssueSummary
```

Expected:
- `** TEST FAILED **`
- scan action or summary screen is missing

- [ ] **Step 3: Implement `ScanRunner` and connect the scanner stack**

Compose the pipeline:
```swift
final class ScanRunner {
    func run(on viewController: UIViewController) throws -> ScanReportBundle {
        let screen = ViewTreeCollector().collect(from: viewController.view, screenName: String(describing: type(of: viewController)))
        let issues = RuleEngine.v1.evaluate(screen: screen)
        return try ReportBundleWriter().write(sessionFrom: screen, issues: issues, sourceWindow: viewController.view.window)
    }
}
```

Have `ScanFlowCoordinator` call `ScanRunner` with the retained source controller, not the toolkit controller:
```swift
guard let sourceViewController else { throw ScanFlowError.missingSourceViewController }
let reportBundle = try scanRunner.run(on: sourceViewController)
```

- [ ] **Step 4: Implement summary presentation, HTML preview, and multi-file sharing**

Keep sharing simple:
```swift
let activity = UIActivityViewController(
    activityItems: [reportBundle.htmlURL, reportBundle.jsonURL, reportBundle.screenshotURL].compactMap { $0 },
    applicationActivities: nil
)
```

Use `WKWebView` inside `ReportPreviewViewController` for the local HTML file.

- [ ] **Step 5: Re-run the scan-flow UI test**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperUITests/ScanFlowUITests/testScanningBrokenButtonsShowsIssueSummary
```

Expected:
- `** TEST SUCCEEDED **`

- [ ] **Step 6: Commit the end-to-end debug scan flow**

Run:
```bash
git add ADAhelper/Debug ADAhelper/Scanner/ScanRunner.swift ADAhelperUITests/ScanFlowUITests.swift
git commit -m "feat: wire end-to-end ADA scan flow"
```

### Task 9: Verify the Full Demo and Add Minimal Run Documentation

**Files:**
- Modify: `ADAhelper/Demo/Screens/BrokenButtonsViewController.swift`
- Modify: `ADAhelper/Demo/Screens/BrokenFormViewController.swift`
- Modify: `ADAhelper/Demo/Screens/DynamicTypeStressViewController.swift`
- Modify: `ADAhelper/Demo/Screens/HealthyBaselineViewController.swift`
- Create: `README.md`

- [ ] **Step 1: Add accessibility identifiers needed by UI tests and report triage**

Examples:
```swift
iconButton.accessibilityIdentifier = "brokenButtons.iconOnly"
emailField.accessibilityIdentifier = "brokenForm.email"
saveButton.accessibilityIdentifier = "healthy.save"
```

- [ ] **Step 2: Run the full unit-test suite**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperTests
```

Expected:
- `** TEST SUCCEEDED **`

- [ ] **Step 3: Run the full UI-test suite**

Run:
```bash
xcodebuild test \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:ADAhelperUITests
```

Expected:
- `** TEST SUCCEEDED **`

- [ ] **Step 4: Write a minimal `README.md` with local usage instructions**

Document:
```md
# ADAhelper

1. Install `xcodegen` if needed.
2. Run `xcodegen generate`.
3. Open `ADAhelper.xcodeproj`.
4. Launch a Debug build.
5. Open a fixture screen, tap `ADA Toolkit`, and scan the current screen.
```

- [ ] **Step 5: Run one final build-for-testing verification**

Run:
```bash
xcodebuild build-for-testing \
  -project ADAhelper.xcodeproj \
  -scheme ADAhelper \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

Expected:
- `** BUILD SUCCEEDED **`

- [ ] **Step 6: Commit the verification and docs**

Run:
```bash
git add ADAhelper/Demo README.md
git commit -m "docs: add run instructions and finalize demo fixtures"
```

## Execution Notes

- Use `@superpowers:test-driven-development` while implementing each task after the project scaffold exists.
- Use `@superpowers:verification-before-completion` before claiming the demo app is complete.
- Keep rules high-confidence; do not expand into VoiceOver rotor simulation or multi-screen workflow scanning during this implementation.
- If `xcodegen` is unavailable and cannot be installed, stop and decide whether to hand-author the `.xcodeproj` or switch to another generator before continuing.
