# Hoigung

Hoigung (开工, "start work" in Cantonese) is a native macOS menu bar app that opens a fresh Codex draft in the right Git worktree with your business context links prefilled.

[Website](https://hoigung.chengpeiquan.com) · [Guide](https://hoigung.chengpeiquan.com/guide) · [Releases](https://github.com/chengpeiquan/hoigung/releases) · [简体中文](README.zh-CN.md)

![Hoigung](docs/public/screenshots/en-window.png)

## Features

- **Automatic Codex repositories**: Reads single repos, plain folders or workspace repos (with nested repos and submodules), and SSH remote projects directly from Codex—no manual import needed. Group cards and launch from the menu bar (or `⌃⌥H`).
- **Multi-worktree cards**: Link multiple local worktrees from the same Codex project on one card (such as frontend and backend repos, or a desktop client and API service), verify every branch, and open them in a multi-root workspace in VS Code or compatible editors.
- **Branch safety check**: Verifies the worktree path and bound branch before opening Codex, stopping if the branch changed.
- **Context links & prompt templates**: Attach labeled links (PRD, design, issue, project tracker) and customize `{{context}}`, `{{worktree}}`, and `{{branch}}` variables. Drafts are never sent automatically.
- **Per-repo code editor**: Use `</>` to open local worktrees in your preferred editor or remote worktrees via Remote SSH in VS Code or compatible editors, with global, group, and repo overrides.
- **Local settings**: No Hoigung account or telemetry. Choose English or Simplified Chinese and opt into daily GitHub release checks.

## Install

Requires **macOS 26+**, **Git**, and the **Codex desktop app** (Codex CLI is used for repository discovery and chat history).

1. Download `Hoigung.dmg` from [GitHub Releases](https://github.com/chengpeiquan/hoigung/releases/latest).
2. Drag **Hoigung** into **Applications** and open it.

Hoigung is currently unsigned. If macOS Gatekeeper blocks the first launch, allow it in **System Settings → Privacy & Security → Open Anyway**, or remove the quarantine attribute after verifying the download:

```sh
xattr -d com.apple.quarantine /Applications/Hoigung.app
```

### SSH projects

1. Configure a host in `~/.ssh/config`. Verify the host key and make sure you can connect without a password prompt. Git and the signed-in Codex CLI must be available on the remote shell’s `PATH`.
2. Add the remote Git repository as an SSH project in Codex. In Hoigung, refresh **Repositories**, click **+** next to the project, then choose a worktree.
3. Click the card to start a named draft on the remote host or copy the prompt, according to your settings. A draft creates a remote thread without sending a message. Use **… → Chat History** to reopen a conversation.

For `</>`, install the Remote SSH extension in VS Code or a compatible editor. Use the same SSH host and port as in Codex. Hoigung uses system SSH and does not store your private key or API key.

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
- [Create Cards](https://hoigung.chengpeiquan.com/guide/first-card)
- [Context-Driven Workflow](https://hoigung.chengpeiquan.com/guide/context-workflow)
- [Workspaces, Remote SSH & Editors](https://hoigung.chengpeiquan.com/guide/workspaces)
- [Prompt Templates](https://hoigung.chengpeiquan.com/guide/templates)
- [When to Use Hoigung](https://hoigung.chengpeiquan.com/guide/comparison)

## License

[MIT](LICENSE) © 2026 [chengpeiquan](https://chengpeiquan.com)
