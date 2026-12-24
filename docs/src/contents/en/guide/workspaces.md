---
title: Workspaces, History & Editors
description: Choose where Codex opens, resume earlier chats, and configure code editors per repository.
order: 3
---

## Workspace modes

Choose how Codex opens a linked worktree in **Settings → Cards & Chats → Open directly in the worktree**.

### Existing Codex project (default)

For example, if you add `~/code` to Codex, opening a card for `~/code/acme-web` keeps the chat in the `code` project. The default prompt identifies the worktree by its relative path inside the project or its full path outside it. Your editor still opens the worktree itself.

- Keeps all related tasks grouped under one Codex workspace instead of cluttering the sidebar with a new entry per worktree.
- Works smoothly when you review Git diffs in your own code editor and use Codex primarily for coding chats.

### Direct worktree

When enabled, Hoigung opens a local worktree directly only if it already has its own Codex project. Otherwise the chat stays in the parent project.

- Exposes that worktree's Git diff directly inside Codex and runs commands in the worktree folder by default.
- Hoigung never adds projects to Codex. If a project is missing, check it in Codex and refresh the repository list.

## Work across repositories with one card

If your frontend and server belong to the same local Codex project, select the frontend worktree first. Under **Linked worktrees → Add worktree**, choose the server repository and worktree. Use separate cards for independent conversations.

The chat stays in the shared Codex project. The default prompt lists the selected directories, and history follows the primary worktree. Cursor and VS Code open these directories in one multi-root workspace. Hoigung preserves the original workspace file when the folder selection changes. SSH cards support one worktree each.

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
