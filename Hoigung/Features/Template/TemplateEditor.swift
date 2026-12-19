import SwiftUI

private struct VariableLayout: Layout {
    let gap: CGFloat = 8

    private func arrange(_ subviews: Subviews, width: CGFloat) -> (size: CGSize, origins: [CGPoint]) {
        var origins: [CGPoint] = []
        var size = CGSize.zero
        var left: CGFloat = 0
        var top: CGFloat = 0
        for view in subviews {
            let item = view.sizeThatFits(.unspecified)
            if left > 0 && left + item.width > width {
                left = 0
                top = size.height + gap
            }
            origins.append(CGPoint(x: left, y: top))
            size.width = max(size.width, left + item.width)
            size.height = max(size.height, top + item.height)
            left += item.width + gap
        }
        return (size, origins)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(subviews, width: proposal.width ?? .infinity).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (view, point) in zip(subviews, arrange(subviews, width: bounds.width).origins) {
            view.place(
                at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), anchor: .topLeading,
                proposal: .unspecified)
        }
    }
}

struct TemplateEditor: View {
    let store: Store
    @State private var text = ""
    @State private var selection: TextSelection?
    var body: some View {
        let sample = Card(
            name: String(localized: "Search Improvements"), group: String(localized: "Website"),
            path: "/repos/site/.worktrees/search", branch: "feat/search",
            contextLinks: [ContextLink(label: "PRD", url: "https://example.com/search")])
        let workspace = store.data.openWorktreeDirectly == true ? sample.path : "/repos/site"
        let preview = try? PromptTemplate.opening(sample, template: text, workspace: workspace)
        DetailPage {
            DetailSection(
                String(localized: "Prompt Prefix"),
                footer: String(
                    localized:
                        "This template applies to all cards. Add {{worktree}} to identify the target when opening the main repository. Leave the template blank to start with an empty draft."
                )
            ) {
                TextEditor(text: $text, selection: $selection).font(.body).frame(minHeight: 95).scrollContentBackground(
                    .hidden)
                Divider()
                VariableLayout {
                    ForEach(PromptTemplate.variables, id: \.0) { key, name in
                        Button(name) {
                            let range: Range<String.Index>
                            if let selection, case .selection(let selected) = selection.indices {
                                range = selected
                            } else {
                                range = text.endIndex..<text.endIndex
                            }
                            let offset = text.distance(from: text.startIndex, to: range.lowerBound)
                            let token = "{{\(key)}}"
                            text.replaceSubrange(range, with: token)
                            selection = TextSelection(
                                insertionPoint: text.index(text.startIndex, offsetBy: offset + token.count))
                        }.fixedSize().help(String(localized: "Insert {{\(key)}}"))
                    }
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
            DetailSection(String(localized: "Preview with sample data")) {
                if let preview {
                    Text(preview.isEmpty ? String(localized: "No prompt prefix") : preview).textSelection(.enabled)
                } else {
                    Text(String(localized: "Check the variables, double braces and length (up to 2,000 characters)."))
                        .foregroundStyle(.red)
                }
            }
            HStack {
                Button(String(localized: "Restore Default")) {
                    selection = nil
                    text = PromptTemplate.standard
                }
                Spacer()
                Button(text == store.data.template ? String(localized: "Saved") : String(localized: "Save Template")) {
                    store.modify { $0.template = text }
                }
                .buttonStyle(.glassProminent).disabled(preview == nil || text == store.data.template)
            }
        }.onAppear { text = store.data.template }
    }
}
