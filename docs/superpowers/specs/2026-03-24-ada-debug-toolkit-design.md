# ADA Debug Toolkit Design

## Summary

Build a `Debug`-only UIKit demo app that embeds an internal accessibility scanner for QE and developers. The tool scans the currently visible screen, applies a focused set of high-confidence accessibility rules, and exports a human-readable HTML report plus a machine-readable JSON report with an annotated screenshot.

The goal is to make common iOS accessibility defects easy to discover and share without requiring Xcode, Accessibility Inspector, or a prewritten UI test. The tool is a screening aid for ADA and VoiceOver readiness, not a full replacement for manual assistive-technology validation on device.

## Context

The workspace is currently empty, so this spec assumes we will create a new demo UIKit app and use common UIKit controls as fixtures. The demo app will prove the toolkit architecture and serve as a reusable harness for future integration into a real application.

The user wants:

- A tool that is more practical and readable than Xcode's built-in accessibility checks.
- A workflow that QE can run from inside the app by turning on a debug feature.
- Automatic checks focused on structural accessibility issues.
- Shareable output in both HTML and JSON.

## Reference Landscape

This design is informed by the current solution landscape as of March 24, 2026:

- Apple `performAccessibilityAudit(for:_:)` in XCUITest supports audit categories including `contrast`, `dynamicType`, `elementDetection`, `hitRegion`, `parentChild`, `sufficientElementDescription`, `textClipped`, `trait`, and `action`.
- Apple accessibility guidance recommends combining automated audits with real assistive-technology testing on device.
- Cash App `AccessibilitySnapshot` is strong for accessibility hierarchy snapshots and regression testing, but is test-target oriented.
- Google `GTXiLib` adds accessibility checks to XCTest teardown and is effective for test automation, but not for an in-app QE workflow.
- EmergeTools `SnapshotPreviews` demonstrates an in-app preview gallery plus accessibility audits for previews, but still centers on previews and test flows.
- Deque `axe-devtools-ios` is a commercial testing solution aimed at automated test environments rather than a custom embedded debug scanner.

## Product Positioning

`V1` is an embedded accessibility screening tool for internal use. It is not a certification engine and does not claim full ADA or VoiceOver compliance. Its job is to surface likely issues quickly, explain them clearly, and make it easy for QE to hand findings to development.

## Goals

- Provide an internal `Debug` entry point to scan the currently visible UIKit screen.
- Traverse the visible view tree and collect accessibility-relevant metadata.
- Evaluate a focused set of high-confidence accessibility rules.
- Export results as both HTML and JSON.
- Include an annotated screenshot in the report for fast triage.
- Ship with a demo app containing representative UIKit screens and intentional accessibility defects.
- Keep the architecture reusable so the toolkit can later be embedded into a real app.

## Non-Goals

- Full automation of real VoiceOver behavior, gestures, rotor interactions, or task completion.
- Shipping this tool in Release builds.
- Solving media accessibility, captions, transcripts, or audio-description validation in `V1`.
- Building a CI service, dashboard, or historical comparison system in `V1`.
- Supporting SwiftUI-first view discovery in `V1`.

## Primary Users

- QE testers who need a simple in-app scan flow and a report they can share.
- Developers who want precise issue explanations and actionable remediation hints.

## User Flow

1. Launch the demo app in a `Debug` build.
2. Open the hidden internal entry point for `ADA Debug Toolkit`.
3. Navigate to a target demo screen.
4. Tap `Scan Current Screen`.
5. Wait for the scanner to collect the visible view tree, capture a screenshot, and evaluate rules.
6. Review the in-app summary screen with issue counts by severity and category.
7. Preview the generated HTML report or export the report bundle through the system share sheet.

## Scope Boundary for V1

`V1` scans only the currently visible UIKit screen and its visible descendant views. The scan focuses on rule-based findings that can be derived from runtime view state with reasonable confidence. Anything that requires full VoiceOver runtime simulation or end-to-end task execution remains outside `V1`.

## Architecture

The system is organized into four runtime layers plus demo fixtures:

### 1. Debug Entry Layer

This layer exposes the toolkit inside the demo app.

Responsibilities:

- Provide a hidden or obvious internal debug entry point.
- Present the toolkit home screen and scan actions.
- Show a scan summary and report preview actions.
- Coordinate report export via the share sheet.

This layer does not inspect views or evaluate rules directly.

### 2. View Tree Collection Layer

This layer inspects the current screen and produces a normalized representation of the visible UIKit hierarchy.

Responsibilities:

- Resolve the active window, visible view controller, and visible root view.
- Traverse descendant views in display order.
- Capture geometry, visibility, accessibility flags, traits, textual content, and parent-child relationships.
- Produce stable element paths for reporting.

Output:

- `CollectedScreen`
- `CollectedElement[]`

### 3. Rule Engine Layer

This layer evaluates collected elements against independent rules. Each rule performs one check and returns zero or more issues.

Responsibilities:

- Run rules over the normalized element tree.
- Keep rule outputs isolated and composable.
- Attach evidence and suggested remediation per issue.
- Preserve rule identifiers for JSON output and future CI reuse.

Output:

- `Issue[]`

### 4. Report Builder Layer

This layer creates final artifacts for people and tools.

Responsibilities:

- Build a report bundle directory for each scan session.
- Generate `report.json`.
- Generate `report.html`.
- Save a full-screen screenshot and per-issue anchors.
- Prepare metadata for in-app preview and export.

Output:

- `ScanReportBundle`

### 5. Demo Fixture Layer

This layer exists to validate the toolkit itself.

Responsibilities:

- Provide common UIKit screens such as forms, buttons, tables, collection views, alerts, toggles, segmented controls, and text fields.
- Include intentionally broken examples to validate each rule.
- Provide at least one mostly-correct screen to prove the tool can produce low-noise reports.

## Core Data Model

### `ScanSession`

Represents one scan execution.

Fields:

- `sessionId`
- `startedAt`
- `finishedAt`
- `deviceModel`
- `osVersion`
- `appVersion`
- `buildNumber`
- `screenName`
- `rootViewControllerClass`
- `summary`

### `CollectedElement`

Represents one normalized view or accessibility node candidate.

Fields:

- `elementId`
- `path`
- `className`
- `accessibilityIdentifier`
- `isVisible`
- `isHidden`
- `alpha`
- `frameInScreen`
- `isUserInteractionEnabled`
- `isAccessibilityElement`
- `accessibilityLabel`
- `accessibilityHint`
- `accessibilityValue`
- `accessibilityTraits`
- `textContent`
- `placeholderText`
- `parentElementId`
- `childElementIds`

### `Issue`

Represents one rule violation.

Fields:

- `id`
- `ruleId`
- `severity`
- `category`
- `title`
- `elementId`
- `elementPath`
- `elementSummary`
- `evidence`
- `suggestion`
- `screenshotAnchor`
- `rawAttributes`

### `ScanSummary`

Aggregated counts for fast display.

Fields:

- `totalIssues`
- `highCount`
- `mediumCount`
- `lowCount`
- `issuesByCategory`

## Rule Taxonomy

`V1` should implement approximately 10 to 15 high-value rules. The first pass should prioritize precision over breadth.

### Discoverability Rules

Purpose: verify that important UI elements are reachable through accessibility.

Initial rule candidates:

- `interactive_missing_accessibility_element`
  - Trigger when an interactive control is visible and enabled but not exposed as an accessibility element.
- `interactive_missing_label`
  - Trigger when an interactive control is exposed to accessibility but has no meaningful label.
- `visible_content_not_exposed`
  - Trigger when prominent text or actionable content is visible but absent from the accessibility surface.

### Semantics Rules

Purpose: verify that accessible elements describe themselves accurately.

Initial rule candidates:

- `conflicting_traits`
  - Trigger when traits imply conflicting roles or invalid semantics.
- `parent_child_accessibility_conflict`
  - Trigger when both a container and its children are exposed in a way that likely causes duplicate or confusing announcements.
- `duplicate_sibling_labels`
  - Trigger when sibling controls share identical labels without extra context.

### Interaction Rules

Purpose: verify that accessible controls are realistically operable.

Initial rule candidates:

- `tap_target_too_small`
  - Trigger when the hit area is smaller than the `44x44pt` guideline.
- `offscreen_or_invalid_frame`
  - Trigger when an accessible element has a nonsensical or effectively unusable frame.
- `covered_or_obscured_interaction`
  - Trigger when a visible accessible element appears blocked by another visible view with interaction enabled.

### Text and Layout Rules

Purpose: find common Dynamic Type and clipping failures.

Initial rule candidates:

- `text_clipped`
  - Trigger when text bounds suggest truncation or clipping in the current layout.
- `dynamic_type_risk`
  - Trigger when text-bearing controls use fonts or layout patterns that are unlikely to scale safely.
- `overlapping_content_risk`
  - Trigger when text or controls visibly overlap after layout.

### Content Quality Rules

Purpose: catch low-value or misleading descriptions.

Initial rule candidates:

- `empty_or_whitespace_label`
  - Trigger when the label exists but is effectively empty.
- `generic_label`
  - Trigger when the label is too generic to be useful, such as `button`, `image`, or `icon`.
- `placeholder_as_only_label`
  - Trigger when form meaning appears to rely only on placeholder text.
- `missing_state_description`
  - Trigger when a stateful control exposes insufficient value or state context.

## Severity Model

Severity must be explicit and deterministic:

- `high`
  - Likely blocks task completion or prevents element discovery.
- `medium`
  - Likely causes confusion, poor semantics, or degraded usability.
- `low`
  - Worth fixing but unlikely to block primary tasks on its own.

Each rule owns its default severity. `V1` does not need dynamic severity scoring.

## Reporting

Each scan writes a report bundle to the app's sandbox, under a predictable directory rooted in `Documents/ADAReports/`.

Bundle contents:

- `report.json`
- `report.html`
- `screenshot.png`
- optional lightweight supporting assets used by the HTML report

### HTML Report

The HTML report is optimized for people.

Required sections:

- Header with app, device, OS, build, screen, and scan timestamp
- Summary cards for `High`, `Medium`, `Low`, and total issue count
- Category summary by rule group
- Screenshot overview with issue anchors
- Issue table or cards containing:
  - title
  - severity
  - category
  - element summary
  - evidence
  - suggested fix
  - raw accessibility details in a collapsible section

### JSON Report

The JSON report is optimized for later automation and comparison.

Required top-level keys:

- `session`
- `summary`
- `screen`
- `issues`
- `elements`
- `artifacts`

The JSON must be stable enough to support future ingestion by scripts or dashboards.

## Screenshot Strategy

The scanner captures one full-screen screenshot at scan time. Each issue stores enough geometry to render an anchor rectangle or marker in the HTML report. `V1` does not need cropped per-issue thumbnails.

## Error Handling

The tool must fail predictably and still produce useful output when possible.

Expected behaviors:

- If the active screen cannot be resolved, the toolkit shows a clear in-app error and does not generate a partial report.
- If screenshot capture fails, the toolkit still generates JSON and HTML with a visible missing-screenshot notice.
- If a single rule throws, the scan continues, records a scanner-internal warning, and still emits other issues.
- If export fails, the report remains saved locally and the UI shows the report directory location.

## Performance Expectations

`V1` should complete a scan quickly enough to feel interactive on a debug build running a representative UIKit screen. The design target is a single-screen scan that generally completes within a few seconds on modern simulator or device hardware. The implementation should prefer simple synchronous collection with careful main-thread boundaries instead of premature concurrency.

## Limitations

This tool does not prove full accessibility compliance. It cannot guarantee:

- real VoiceOver reading order
- rotor behavior
- custom gesture discoverability
- end-to-end task completion with assistive technologies
- correctness of every custom control's spoken experience

Manual device testing with VoiceOver and other assistive technologies remains required for critical flows.

## Verification Strategy

The toolkit should be validated at three levels:

### Unit Tests

- Rule-specific tests using synthetic `CollectedElement` inputs
- Data-model serialization tests for report stability

### Demo Fixture Validation

- Demo screens intentionally seeded with known defects
- Assertions that expected rules fire and unrelated rules remain quiet

### Manual Sanity Checks

- Run the scanner on sample screens
- Compare tool output with limited manual VoiceOver checks on the same screens
- Confirm severity and remediation text feel trustworthy to QE and developers

## Delivery Plan Boundary

This spec covers one implementable subsystem: a `Debug`-only embedded accessibility scanner plus demo app fixtures and report generation. It does not include CI integration, production-app embedding, or advanced assistive-technology simulation. Those can be planned later as follow-on phases.

## Future Extensions

These are explicitly out of scope for the first implementation plan but align with the architecture:

- import Apple XCUITest accessibility audit results into the same issue format
- compare scan sessions across builds
- add SwiftUI collection support
- add screen-to-screen workflow scanning
- add richer heuristics for focus order and grouping

## Final Recommendation

The recommended `V1` is a `Debug`-only `ADA Debug Toolkit` embedded in a new UIKit demo app. It scans the visible screen, applies a small and trustworthy rule set, and exports HTML plus JSON with an annotated screenshot. This directly matches the intended QE workflow while preserving a clean path to later CI or real-app integration.
