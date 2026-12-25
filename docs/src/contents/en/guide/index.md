---
title: Installation
description: Install Hoigung on macOS 26+, allow first launch, or build from source.
order: 1
---

Requirements:

- **macOS 26 or later**
- **Git** (local repositories, or remote repositories over SSH)
- **Codex desktop app** (Codex CLI is used for repository discovery and chat history)

## Install from DMG

1. Download `Hoigung.dmg` from [GitHub Releases](https://github.com/chengpeiquan/hoigung/releases/latest) and open it.
2. Drag **Hoigung** into **Applications**.
3. Open **Hoigung** from Applications or Launchpad.

![Hoigung DMG installer](/screenshots/dmg-install.png)

## First launch (unsigned build)

Hoigung is distributed without an Apple Developer ID signature or notarization. If macOS Gatekeeper blocks the first launch:

1. Open **System Settings → Privacy & Security**, scroll to **Security**, and click **Open Anyway** next to Hoigung.
2. Or clear the quarantine attribute in Terminal after verifying the download, then reopen Hoigung:

```sh
xattr -d com.apple.quarantine /Applications/Hoigung.app
```

## Build from source

Local Xcode builds run without Gatekeeper prompts:

```sh
git clone https://github.com/chengpeiquan/hoigung.git
cd hoigung
xcodebuild -project Hoigung.xcodeproj -scheme Hoigung -configuration Release build
```

## Permissions & preferences

- **Repositories inside `Documents`**: Allow access when macOS prompts. To change it later, open **System Settings → Privacy & Security → Files and Folders → Hoigung**, enable **Documents Folder**, and refresh **Repositories**.
- **Language, shortcut & updates**: Configure English / Simplified Chinese, a global shortcut (e.g. `⌃⌥H`), and daily GitHub release checks in **Settings**.
