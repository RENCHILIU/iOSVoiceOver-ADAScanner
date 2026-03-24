import UIKit

final class DemoCatalogViewController: UITableViewController {
    private let screens = DemoScreen.allCases

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Demo Screens"
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        screens.count
    }

    override func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        let screen = screens[indexPath.row]
        cell.textLabel?.text = screen.title
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let screen = screens[indexPath.row]
        navigationController?.pushViewController(screen.makeViewController(), animated: true)
    }
}
