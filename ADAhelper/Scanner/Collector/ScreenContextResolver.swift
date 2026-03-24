import UIKit

struct ScreenContextResolver {
    func screenName(for viewController: UIViewController) -> String {
        if let title = viewController.title?.trimmingCharacters(in: .whitespacesAndNewlines),
           !title.isEmpty {
            return title
        }

        return String(describing: type(of: viewController))
    }

    func sourceWindow(for viewController: UIViewController) -> UIWindow? {
        viewController.viewIfLoaded?.window
    }
}
