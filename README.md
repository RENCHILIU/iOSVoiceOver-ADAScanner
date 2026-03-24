# ADAhelper

ADAhelper is a Debug-only UIKit demo app for scanning the current screen for high-confidence accessibility defects.

## Run locally

1. Install `xcodegen` if needed.
2. Run `xcodegen generate`.
3. Open `ADAhelper.xcodeproj` in Xcode.
4. Build and run the `ADAhelper` scheme in `Debug`.
5. Open a fixture screen, tap `ADA Toolkit`, and choose `Scan Current Screen`.

## What it exports

- `report.html` for QE-friendly review
- `report.json` for structured issue data
- `screenshot.png` for visual context
