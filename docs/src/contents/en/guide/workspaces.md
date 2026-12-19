---
title: Workspaces, History & Editors
description: Choose where Codex opens, resume earlier chats, and configure code editors per repository.
order: 3
---

## Workspace modes

Choose how Codex opens a linked worktree in **Settings → New Codex Chat → Open directly in the worktree**.

### Main repository (default)

Opens the main repository (e.g. `~/code/acme-web`) and specifies the target worktree inside the prefilled draft (`.worktrees/search-index` for worktrees inside the repo, or the full path for external worktrees).

- Keeps all related tasks grouped under one Codex workspace instead of cluttering the sidebar with a new entry per worktree.
- Works smoothly when you review Git diffs in your own code editor and use Codex primarily for coding chats.

### Direct worktree

Opens the worktree directory itself (e.g. `~/code/acme-web/.worktrees/search-index`) as the Codex workspace.

- Exposes that worktree's Git diff directly inside Codex and runs commands in the worktree folder by default.
- Trade-off: Codex may list each worktree folder as its own workspace in the sidebar.

## Chat history vs. fresh draft

- **Fresh draft**: Click the card itself to start a new Codex conversation with the same worktree and context links.
- **Resume earlier chat**: Open **… → Chat History** on a card to browse earlier chats for that worktree, or switch to **Recent Chats** in the menu bar popover to see recent conversations across all active cards.

## Open in your code editor

Click **`</>`** on any card (in the main window or menu bar popover) to open its worktree folder in a code editor.

Hoigung detects installed editors including VS Code, Zed, Cursor, Xcode, Android Studio, Sublime Text, Nova, and BBEdit. Any other macOS app can be added in **Settings → Code Editor → Choose Another App…**.

Editor overrides follow this order (highest priority first):

1. **Repository**: **Repositories → … → Code Editor**.
2. **Group**: Right-click a group in the sidebar → **Code Editor**.
3. **Global default**: **Settings → Code Editor**.

A typical setup: set **VS Code** globally, override the **Mobile** group to **Xcode**, and override one Android repo inside that group to **Android Studio**.
