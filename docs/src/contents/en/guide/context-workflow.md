---
title: Context-Driven Workflow
description: Attach multiple context links so every fresh Codex chat starts with PRDs, designs, staging URLs, and shared progress.
order: 3
---

Code lives in your Git worktree, while PRDs, Figma designs, API specs, staging URLs, and QA notes live in separate tools. Each Hoigung card holds up to 5 labeled context links that prefill into every new Codex draft and stay one click away in the card menu.

## Let AI keep the tracker current

Updating project trackers by hand rarely lasts. Paired with MCP servers, CLIs, or Skills for Notion, Linear, GitHub Projects, Jira, or Lark Base, AI can maintain the tracker as part of the coding loop:

1. Keep the PRD, design links, API contracts, staging URLs, and per-platform status in one shared project doc or table.
2. Click the card in Hoigung so Codex starts with both the local worktree and those links, reading the latest specs and upstream deliverables before writing code.
3. After implementing and verifying a change, ask Codex to write the current status, test results, and staging info back to the same tracker.
4. When a thread goes off track, open a fresh chat from the card without losing business background.

## What to put in context links

Keep it lightweight so both engineers and AI can scan it quickly:

- **Spec & scope**: Current release PRD or scope doc.
- **Role-specific assets**: Figma links for UI work; OpenAPI or schema docs for API integration.
- **Staging environment**: Test URL, role descriptions, and known constraints (no plaintext passwords).
- **Execution log**: What was implemented, what passed, and what still needs verification.

## One task across multiple repositories

- **One shared chat**: If the repositories belong to the same local Codex project, add extra directories under **Linked worktrees** on a single card. See [Workspaces & multi-repo tasks](/guide/workspaces#workspaces--multi-repo-tasks).
- **Separate chats**: For independent threads, different Codex projects, or SSH repositories, create the first card with your links and use **Duplicate as New Card…** to reuse them. See [Duplicate from an existing card](/guide/first-card#duplicate-from-an-existing-card).

## Role-based handoffs & habits

- **Owner / PM**: Ask AI for a read-only summary across platforms, blockers, and what is ready for QA vs. verified.
- **Engineer**: Launch from the card, implement and self-test, then update your platform's status (`In Progress` / `Integrating` / `Done`).
- **QA**: Verify completed platform tasks in the listed environment and append pass/fail results and repro steps.

Two habits keep the tracker reliable: state "read-only" explicitly when checking progress, and keep the tracker as an index so AI reads the source PRD, API spec, or PR for details.
