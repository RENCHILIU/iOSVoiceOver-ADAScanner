import UIKit

struct VisibilityEvaluator {
    func isVisible(_ view: UIView, within rootView: UIView) -> Bool {
        guard !view.isHidden, view.alpha > 0.01, !view.bounds.isEmpty else {
            return false
        }

        let frame = view.convert(view.bounds, to: rootView)
        return frame.width > 0 && frame.height > 0 && frame.intersects(rootView.bounds)
    }
}
