import UIKit

final class ScreenshotCapturer {
    func capture(from view: UIView) -> UIImage? {
        let bounds = view.bounds
        guard !bounds.isEmpty else {
            return nil
        }

        let renderer = UIGraphicsImageRenderer(bounds: bounds)
        return renderer.image { _ in
            view.drawHierarchy(in: bounds, afterScreenUpdates: true)
        }
    }

    func capture(from window: UIWindow) -> UIImage? {
        let bounds = window.bounds
        guard !bounds.isEmpty else {
            return nil
        }

        let renderer = UIGraphicsImageRenderer(bounds: bounds)
        return renderer.image { _ in
            window.drawHierarchy(in: bounds, afterScreenUpdates: true)
        }
    }
}
