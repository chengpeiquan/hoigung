import Foundation

enum PromptTemplate {
    private struct Format {
        let template: String
        let marker: String
        let prefix: String
        let worktreeOnly: String
        let contextOnly: String

        init(bundle: Bundle) {
            template = String(localized: "Continue in worktree {{worktree}}. Context: {{context}}", bundle: bundle)
            marker = String(localized: "Worktree: ", bundle: bundle)
            prefix = String(localized: "Continue in worktree {{worktree}}. Context: ", bundle: bundle)
            worktreeOnly = String(localized: "Work in {{worktree}}.", bundle: bundle)
            contextOnly = String(localized: "Context: {{context}}", bundle: bundle)
        }
    }

    private static let current = Format(bundle: .main)
    private static let formats =
        [current]
        + Bundle.main.localizations.compactMap { language -> Format? in
            guard let url = Bundle.main.url(forResource: language, withExtension: "lproj"),
                let bundle = Bundle(url: url)
            else { return nil }
            return Format(bundle: bundle)
        }
    static let standard = current.template
    static let variables = [
        ("worktree", String(localized: "Worktree")), ("branch", String(localized: "Branch")),
        ("context", String(localized: "Context Links")), ("category", String(localized: "Group")),
        ("name", String(localized: "Task Name")), ("path", String(localized: "Full Path")),
    ]

    private static func contextValue(for card: Card) -> String {
        let links = card.validContextLinks
        guard !links.isEmpty else { return "" }
        let values = links.map { link in
            let value = link.validURL?.absoluteString ?? link.url
            return link.label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? value : "\(link.label.trimmingCharacters(in: .whitespacesAndNewlines)): \(value)"
        }
        return values.count == 1 ? values[0] : "\n" + values.map { "- \($0)" }.joined(separator: "\n")
    }

    private static func render(_ template: String, _ card: Card, worktree: String) throws -> String {
        let fields = [
            "worktree": worktree, "branch": card.branch, "context": contextValue(for: card),
            "category": card.group, "name": card.name, "path": card.path,
        ]
        var rest = template[...]
        var output = ""
        while let opening = rest.range(of: "{{") {
            let literal = rest[..<opening.lowerBound]
            rest = rest[opening.upperBound...]
            guard !literal.contains("}}"), let closing = rest.range(of: "}}"),
                let value = fields[String(rest[..<closing.lowerBound])]
            else { throw AppError(String(localized: "Check the template variables and double braces.")) }
            output += literal + value
            rest = rest[closing.upperBound...]
        }
        guard !rest.contains("}}"), template.count <= 2000 else {
            throw AppError(String(localized: "Check the template format. Use up to 2,000 characters."))
        }
        return (output + rest).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func targetPath(_ path: String, workspace: String) -> String {
        let root = URL(filePath: workspace, directoryHint: .isDirectory).standardizedFileURL.pathComponents
        let target = URL(filePath: path, directoryHint: .isDirectory).standardizedFileURL.pathComponents
        guard target.count > root.count, target.starts(with: root) else { return path }
        return target.dropFirst(root.count).joined(separator: "/")
    }

    static func matchingWorktree(in preview: String, workspace: String, trees: [Worktree]) -> Worktree? {
        for format in formats {
            let prefixes = [format.prefix, format.worktreeOnly]
            guard preview.hasPrefix(format.marker)
                || prefixes.contains(where: { preview.hasPrefix($0.components(separatedBy: "{{worktree}}")[0]) })
            else { continue }
            for tree in trees where (tree.workspace == workspace || tree.repository == workspace) && tree.path != workspace {
                let target = targetPath(tree.path, workspace: workspace)
                if preview.hasPrefix(format.marker + tree.path + "\n")
                    || preview.hasPrefix(format.marker + target + "\n")
                    || prefixes.contains(where: { preview.hasPrefix($0.replacingOccurrences(of: "{{worktree}}", with: target)) })
                {
                    return tree
                }
            }
        }
        return nil
    }

    static func clipboardText(_ card: Card, template: String, workspace: String) throws -> String {
        if card.links.isEmpty, workspace == card.path, card.validContextLinks.isEmpty,
            let format = formats.first(where: { $0.template == template })
        {
            return try render(format.worktreeOnly, card, worktree: card.path)
        }
        return try opening(card, template: template, workspace: workspace)
    }

    static func opening(_ card: Card, template: String, workspace: String) throws -> String {
        let text = try primaryOpening(card, template: template, workspace: workspace)
        guard !card.links.isEmpty, !template.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return text }
        let primary = current.marker + targetPath(card.path, workspace: workspace)
        let paths = card.links.map { "- " + targetPath($0.path, workspace: workspace) }
        let intro = formats.contains(where: { $0.template == template }) && workspace != card.path ? text : primary
        var lines = [intro, String(localized: "Linked worktrees:")] + paths
        if intro != text && !text.isEmpty { lines.append(text) }
        return lines.joined(separator: "\n")
    }

    private static func primaryOpening(_ card: Card, template: String, workspace: String) throws -> String {
        let direct = workspace == card.path
        let target = direct ? card.directory : targetPath(card.path, workspace: workspace)
        if let format = formats.first(where: { $0.template == template }) {
            if card.validContextLinks.isEmpty {
                return direct ? "" : try render(format.worktreeOnly, card, worktree: target)
            }
            if direct { return try render(format.contextOnly, card, worktree: target) }
        }
        return try render(template, card, worktree: target)
    }

    static func chatLink(threadID: String, hostID: String?, prompt: String = "") throws -> URL {
        guard UUID(uuidString: threadID) != nil else { throw AppError(String(localized: "Could not create a chat link.")) }
        let items = hostID.map { [URLQueryItem(name: "hostId", value: $0)] } ?? []
        return try link(route: threadID, items: items, text: prompt)
    }

    static func draft(_ card: Card, template: String, workspace: String, projectID: String? = nil) throws -> URL {
        let text = try opening(card, template: template, workspace: workspace)
        var items = [URLQueryItem(name: "path", value: workspace)]
        if let projectID { items.append(URLQueryItem(name: "projectId", value: projectID)) }
        return try link(route: "new", items: items, text: text)
    }

    private static func link(route: String, items: [URLQueryItem], text: String) throws -> URL {
        var parts = URLComponents()
        parts.scheme = "codex"
        parts.host = "threads"
        parts.path = "/" + route
        var items = items
        if !text.isEmpty { items.append(URLQueryItem(name: "prompt", value: text + "\n\n")) }
        if !items.isEmpty { parts.queryItems = items }
        parts.percentEncodedQuery = parts.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
            .replacingOccurrences(of: ":", with: "%3A")
        guard let link = parts.url else { throw AppError(String(localized: "Could not create a chat link.")) }
        return link
    }
}
