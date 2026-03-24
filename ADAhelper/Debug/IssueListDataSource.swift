import UIKit

final class IssueListDataSource: NSObject, UITableViewDataSource {
    private var issues: [Issue]

    init(issues: [Issue] = []) {
        self.issues = issues
    }

    func update(issues: [Issue]) {
        self.issues = issues
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        issues.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "IssueCell")
            ?? UITableViewCell(style: .subtitle, reuseIdentifier: "IssueCell")
        let issue = issues[indexPath.row]
        cell.textLabel?.text = issue.ruleId
        cell.textLabel?.numberOfLines = 0
        cell.detailTextLabel?.text = "\(issue.severity.displayName) · \(issue.elementIdentifier ?? issue.elementPath)"
        cell.detailTextLabel?.numberOfLines = 0
        return cell
    }
}
