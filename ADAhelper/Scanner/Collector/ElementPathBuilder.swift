import UIKit

struct ElementPathBuilder {
    func path(for view: UIView, indexPath: [Int]) -> String {
        let joinedIndexPath = indexPath.map(String.init).joined(separator: ".")
        return "\(String(describing: type(of: view)))[\(joinedIndexPath)]"
    }
}
