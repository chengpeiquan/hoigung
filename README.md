# Hoigung

Hoigung (开工, "start work" in Cantonese) is a native macOS menu bar app that opens a fresh Codex draft in the right Git worktree with your business context links prefilled.

[Website](https://hoigung.chengpeiquan.com) · [Guide](https://hoigung.chengpeiquan.com/guide) · [Releases](https://github.com/chengpeiquan/hoigung/releases) · [简体中文](README.zh-CN.md)

![Hoigung](docs/public/screenshots/en-window.png)

## Features

- **One card per worktree**: Save local Git worktrees by group, pin priorities, and launch from the menu bar (or a global shortcut like `⌃⌥H`).
- **Branch safety check**: Verifies the worktree path and bound branch before opening Codex, stopping if the branch changed.
- **Context links & prompt templates**: Attach optional labeled links (PRD, design, issue, project tracker) and customize `{{context}}`, `{{worktree}}`, and `{{branch}}` variables. Drafts are never sent automatically.
- **Per-repo code editor**: Open any worktree with `</>` in VS Code, Cursor, Zed, Xcode, or any app using global, group, and repository overrides.
- **100% local**: No telemetry, no sign-in, bilingual UI (English / Simplified Chinese), and optional daily GitHub release checks.

## Install

Requires **macOS 26+**, **Git**, and the **Codex desktop app** (Codex CLI is used for repository discovery and chat history).

1. Download `Hoigung.dmg` from [GitHub Releases](https://github.com/chengpeiquan/hoigung/releases/latest).
2. Drag **Hoigung** into **Applications** and open it.

Hoigung is currently unsigned. If macOS Gatekeeper blocks the first launch, allow it in **System Settings → Privacy & Security → Open Anyway**, or remove the quarantine attribute after verifying the download:

```sh
xattr -d com.apple.quarantine /Applications/Hoigung.app
```

### Build from source

```sh
git clone https://github.com/chengpeiquan/hoigung.git
cd hoigung
xcodebuild -project Hoigung.xcodeproj -scheme Hoigung -configuration Release build
```

Run `scripts/package-release.sh` to build `Hoigung.dmg` and `Hoigung.zip`.

## Documentation

Full guides and an interactive prompt template playground are available at **[hoigung.chengpeiquan.com](https://hoigung.chengpeiquan.com/guide)**:

- [Installation](https://hoigung.chengpeiquan.com/guide)
- [Create Your First Card](https://hoigung.chengpeiquan.com/guide/first-card)
- [Context-Driven Workflow](https://hoigung.chengpeiquan.com/guide/context-workflow)
- [Workspaces, History & Editors](https://hoigung.chengpeiquan.com/guide/workspaces)
- [Prompt Templates](https://hoigung.chengpeiquan.com/guide/templates)
- [When to Use Hoigung](https://hoigung.chengpeiquan.com/guide/comparison)

## License

[MIT](LICENSE) © 2026 [chengpeiquan](https://chengpeiquan.com)
