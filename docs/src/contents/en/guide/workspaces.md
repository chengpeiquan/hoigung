---
title: Workspaces, Remote SSH & Editors
description: Choose where Codex opens, work with workspace repositories and multi-worktree cards, configure remote SSH development, and set code editors per repository.
order: 4
---

## Reuse the parent Codex project

This workflow is built for reviewing Git diffs in a dedicated code editor while using Codex for coding conversations.

In Codex, you only need to add the main repository or a parent folder—not every individual worktree. Tasks under the same project stay in one Codex workspace and automatically pick up the top-level `AGENTS.md`, skills, and tooling conventions.

For example, after adding `~/code` to Codex, opening a card for `~/code/acme-web` keeps the chat in the `code` project. The default prompt identifies the target worktree using a relative path inside the project or a full path outside it.

### Open the worktree directly

To view a worktree's Git diff inside Codex and run commands in that directory, enable **Settings → Cards & Chats → Open directly in the worktree**.

Because Hoigung never adds new projects to Codex for you, this option only applies to single-worktree local cards whose worktree directory has been added as its own Codex project.

## Workspaces & multi-repo tasks

### Top-level folders & nested repos

When a top-level workspace folder holds shared `AGENTS.md`, skills, and scripts with multiple independent repositories and Git submodules underneath, add only the top-level folder to Codex.

Opening a nested repository card keeps the Codex chat in the top-level project and points the opening prompt to the target worktree, while clicking `</>` opens the target repository worktree in the code editor.

### Directory example

Take a desktop client + backend workspace layout as an example:

```text
acme-workspace/                        # Add to Codex (AGENTS.md, skills & scripts)
├── desktop/                           # Desktop client repo (contains submodule packages/core)
│   └── .worktrees/billing-v2/         # Primary task copy → main worktree
└── api/                               # Backend service repo
    └── .worktrees/billing-v2/         # Companion copy → linked worktree
```

- **Main worktree**: Pick the task copy being edited (such as `desktop/.worktrees/billing-v2`), or the main directory (`desktop`) when only reading code. The outer `acme-workspace` folder rarely needs its own card.
- **Linked worktrees**: Add another repository's worktree (such as `api/.worktrees/billing-v2`) when one feature spans multiple repositories; leave it empty for single-repo tasks.
- **Submodules**: When a submodule lives inside the selected worktree (such as `packages/core`), opening the parent directory already provides access—no need to link it again.

### Multiple worktrees on one card

When one task spans multiple repositories under the same local Codex project, add extra repositories and worktrees under **Linked worktrees** on the card.

Hoigung checks every linked branch before launch, appends linked directories whenever the prompt template is non-empty, and tracks chat history by the primary worktree. VS Code and compatible editors open these directories in a multi-root workspace. Use separate cards for independent conversations.

## Remote SSH development

Add a remote Git repository as an SSH project in Codex, then refresh **Repositories** in Hoigung to see remote entries marked with a network icon and `Host · Remote Path`, and click **`+`** to create a card. Clicking a card verifies the remote path and branch before starting a remote Codex draft or copying the prompt; open **Chat History** from the card's **…** menu to resume earlier remote threads.

Before using SSH projects, make sure:

- **Passwordless SSH**: Configure the host in `~/.ssh/config`, verify the host key, and ensure passwordless login works. Git and a signed-in Codex CLI must be on the remote shell's `PATH`. Hoigung uses system SSH and never stores private keys or API keys.
- **Remote editor**: Opening with `</>` requires **VS Code** (or a compatible editor with the Remote SSH extension), using the same SSH host and port as in Codex.
- **Single worktree**: SSH cards currently support one worktree each.

## Chat history vs. fresh draft

Click a card to start a new Codex conversation with the same worktree and context links. To continue an earlier thread, open **Chat History** from the card's **…** menu, or switch to **Recent Chats** in the menu bar popover to see recent conversations across all active cards.

## Open in your code editor

Click **`</>`** on any card (in the main window or menu bar popover) to open its worktree folder in a code editor.

Hoigung detects installed editors including VS Code, Zed, Xcode, Android Studio, and Sublime Text, and any other `.app` can be chosen in **Settings → Code Editor**. **Multi-worktree cards** and **SSH remote worktrees** currently support **VS Code** and compatible editors.

Editor overrides follow this order (highest priority first):

1. **Repository**: Open the **…** menu next to a repository in **Repositories** and choose **Code Editor**.
2. **Group**: Right-click a group in the sidebar → **Code Editor**.
3. **Global default**: **Settings → Code Editor**.

A typical setup: set **VS Code** globally, override the **Mobile** group to **Xcode**, and override one Android repo inside that group to **Android Studio**.
