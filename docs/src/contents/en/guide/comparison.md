---
title: When to Use Hoigung
description: How Hoigung connects Codex and your code editor for day-to-day product engineering, and how it compares with full ADEs.
order: 5
---

Hoigung is built for engineers juggling multiple real product tasks at work—where every task comes with a Git worktree, a branch, PRDs, designs, staging environments, and code reviews across more than one repository.

## With Codex & Editors

In day-to-day work, **Codex desktop** and **code editors** (VS Code, Cursor, Zed, Xcode) serve two separate jobs and have little awareness of each other:

- **Codex desktop** handles AI coding sessions and quick worktree tasks, yet switching across several long-running business tasks still means finding the right folder, checking the branch, and pasting context links again.
- **Code editors** handle file editing, debugging, and inspecting tree-structured Git diffs, normally focused on one workspace window at a time.

Both tools work well on their own, yet bouncing between them across three or four active tasks leaves a gap. Hoigung fills that gap from the macOS menu bar:

- **For Codex**: Gives each task a persistent card that verifies the worktree path and branch, prefills your context links, and lets you resume chat history or start a clean draft in one click.
- **For code editors**: Gives every card a `</>` button that opens the exact worktree folder in the right editor for that repository or group (for example VS Code for web, Xcode for iOS).

## Compared to Full ADEs

Full Agent Development Environments such as Orca, Mira, and T3 Code provide multi-agent orchestration, built-in task boards, autonomous bots, and cloud sandboxes. They are built for developers who want a heavy-duty, all-in-one workstation.

In typical product teams, however, requirements, designs, issue trackers, and QA environments already live in existing tools, and engineers still want full control over code quality inside their familiar editor. Hoigung keeps that existing stack intact and adds only a lightweight menu bar layer on top.

## Good Fit

- Juggle several active local Git worktrees across one or more business repositories.
- Use Codex desktop for AI coding while reviewing tree diffs and maintaining code quality in VS Code, Cursor, Zed, or Xcode.
- Frequently start fresh Codex chats and want the worktree path plus PRD, design, or tracker links prefilled automatically.
- Prefer a lightweight, 100% local macOS menu bar utility over migrating to a heavy workspace host.

## Probably Not Needed

- Work on one repository and one branch at a time.
- Handle all AI coding inside a single editor and rarely open the Codex desktop app.
- Want an all-in-one ADE with autonomous background bots, cloud sandboxes, or built-in multi-agent pipelines.
