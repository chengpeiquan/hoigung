---
title: Context-Driven Workflow
description: Use a single project hub link to give every fresh Codex chat full business context and let AI keep progress up to date.
order: 3
---

Code lives in your Git worktree, while business context usually lives everywhere else: PRDs, Figma designs, API specs, staging URLs, and QA notes.

When you open a fresh Codex chat—whether switching tasks or discarding a session that went off track—re-explaining where every document and test environment lives slows you down. Hoigung's link field is designed to carry **one context hub URL** into every new draft.

## Why context links work

Traditional project trackers often go stale because updating statuses, test URLs, and handoff notes by hand takes real effort.

With AI coding tools (paired with MCP servers, CLIs, or Skills for tools like Notion, Linear, GitHub Projects, Jira, or Lark Base), the dynamic flips:

1. **One shared source of truth**: Put the PRD, design links (for frontend/mobile), API contracts, staging environment, and current task status in a single project doc or table.
2. **AI reads before coding**: Clicking a card in Hoigung hands Codex both the local Git worktree and the context links. Codex reads the latest specs, upstream deliverables, and previous notes before touching code.
3. **AI writes progress back**: After implementing and verifying a change, ask Codex to record the branch, build/test result, and remaining caveats back to the same hub.
4. **Reset chats freely**: Because the state lives in the context hub rather than inside a single chat thread, you can start a fresh Codex session anytime without losing background.

## What to put in your context hub

Keep the hub lightweight so both humans and AI can scan it quickly:

- **Spec & scope**: Link to the PRD or milestone scope for the current release.
- **Role-specific assets**: Figma links for UI work; OpenAPI or schema links for API integration.
- **Environment & build**: Staging URL, test accounts (role description only—never plaintext passwords), and known constraints.
- **Execution log**: Short entries for what was implemented, what passed verification, and what still needs testing.

## One task across multiple repositories

When a single feature spans multiple repositories in the same group (such as frontend and backend repos) and shares the same PRD, design, or project tracker links:

1. Create the first card and fill in its context links.
2. Open the card menu and click **Duplicate as New Card…**—Hoigung copies the task name and context links, and defaults to the next repository in the same group.
3. Pick the target worktree and save. The duplicated card is inserted right after the original, and repository labels make each card easy to tell apart in both the main window and menu bar.

## Role-based handoffs

When multiple roles share the same project hub link:

- **Owner / PM**: Ask AI to summarize progress across platforms, highlight blockers, and distinguish tasks ready for QA from tasks already verified (read-only check).
- **Engineer**: Point Hoigung to your local worktree and the hub link. Let AI read the PRD and API spec, implement, self-test, and update your platform's status and test notes.
- **QA**: Read completed platform tasks from the same hub, verify in the listed staging environment, and append pass/fail evidence without overwriting earlier runs.

## Practical habits

- **Reuse the same link across fresh chats**: Keep one card per worktree and let every new session point back to the same hub.
- **Be explicit about read vs. write**: Say "read-only, do not update the tracker" when checking status; explicitly state when AI should update progress, deploy, or close issues.
- **Treat source links as authoritative**: Keep summaries concise and let AI follow linked PRDs, PRs, or OpenAPI specs for the latest details.
- **Keep secrets out of trackers**: Record test roles or environment references instead of plaintext credentials.
