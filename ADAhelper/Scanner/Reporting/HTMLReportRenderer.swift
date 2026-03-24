import Foundation

struct HTMLReportRenderer {
    func render(session: ScanSession) -> String {
        let issuesHTML = session.issues.map { issue in
            """
            <tr>
              <td>\(escape(issue.ruleId))</td>
              <td>\(escape(issue.severity.displayName))</td>
              <td>\(escape(issue.category.displayName))</td>
              <td>\(escape(issue.elementIdentifier ?? issue.elementPath))</td>
              <td>\(escape(issue.message))</td>
              <td>\(escape(issue.suggestion))</td>
            </tr>
            """
        }.joined(separator: "\n")

        return """
        <!DOCTYPE html>
        <html lang="en">
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width, initial-scale=1">
          <title>ADA Scan Report</title>
          <style>
            :root {
              color-scheme: light;
              --ink: #1f2933;
              --muted: #6b7280;
              --paper: #f8fafc;
              --card: #ffffff;
              --line: #d9e2ec;
              --high: #b91c1c;
              --medium: #b45309;
              --low: #1d4ed8;
            }
            body {
              margin: 0;
              padding: 32px;
              font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
              background: linear-gradient(180deg, #eef2ff 0%, var(--paper) 40%);
              color: var(--ink);
            }
            h1, h2 {
              margin: 0 0 12px;
            }
            .meta, .card-grid, table {
              margin-top: 20px;
            }
            .card-grid {
              display: grid;
              grid-template-columns: repeat(3, minmax(120px, 1fr));
              gap: 12px;
            }
            .card {
              background: var(--card);
              border: 1px solid var(--line);
              border-radius: 14px;
              padding: 16px;
              box-shadow: 0 10px 24px rgba(15, 23, 42, 0.06);
            }
            .card strong {
              display: block;
              font-size: 32px;
              margin-top: 8px;
            }
            .high { color: var(--high); }
            .medium { color: var(--medium); }
            .low { color: var(--low); }
            table {
              width: 100%;
              border-collapse: collapse;
              background: var(--card);
              border: 1px solid var(--line);
              border-radius: 14px;
              overflow: hidden;
            }
            th, td {
              text-align: left;
              padding: 12px;
              border-bottom: 1px solid var(--line);
              vertical-align: top;
            }
            th {
              font-size: 13px;
              text-transform: uppercase;
              letter-spacing: 0.04em;
              color: var(--muted);
              background: #f8fafc;
            }
            .meta p {
              margin: 6px 0;
              color: var(--muted);
            }
          </style>
        </head>
        <body>
          <h1>ADA Scan Report</h1>
          <div class="meta">
            <p>Screen: \(escape(session.screen.screenName))</p>
            <p>Generated: \(escape(timestamp(session.createdAt)))</p>
            <p>Issues Found: \(session.summary.totalIssues)</p>
          </div>
          <div class="card-grid">
            <section class="card">
              <span class="high">High</span>
              <strong>\(session.summary.highCount)</strong>
            </section>
            <section class="card">
              <span class="medium">Medium</span>
              <strong>\(session.summary.mediumCount)</strong>
            </section>
            <section class="card">
              <span class="low">Low</span>
              <strong>\(session.summary.lowCount)</strong>
            </section>
          </div>
          <h2>Issues Found</h2>
          <table>
            <thead>
              <tr>
                <th>Rule</th>
                <th>Severity</th>
                <th>Category</th>
                <th>Element</th>
                <th>Why</th>
                <th>Suggestion</th>
              </tr>
            </thead>
            <tbody>
              \(issuesHTML)
            </tbody>
          </table>
        </body>
        </html>
        """
    }

    private func timestamp(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        return formatter.string(from: date)
    }

    private func escape(_ value: String) -> String {
        value
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&#39;")
    }
}
