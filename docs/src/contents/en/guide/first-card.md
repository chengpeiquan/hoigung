---
title: Create Cards
description: See where repositories come from, create or duplicate worktree cards, and open Codex drafts from the menu bar.
order: 2
---

## Repositories & groups

Hoigung reads projects directly from Codex. Single repositories, nested repositories inside a plain folder or workspace repository, checked-out Git submodules, and SSH remote projects appear automatically under **Repositories**. After adding or removing projects in Codex, refresh the list to sync.

Switch between **By project** and **By group**, search across repositories, or open the **…** menu next to a repository to assign a group or choose its code editor. To open a worktree or launch Codex, click **`+`** next to the repository to add it as a card first.

## Create a new card

Click **`+`** in the top-right toolbar of **All Worktrees** or any group (or press `⌘N`), or click **`+`** next to a repository in **Repositories**. Inside a group, **`+`** lists repositories in that group.

Pick a target **Worktree** and Hoigung fills in the card name automatically—click **Save** to finish. When you have multiple repositories, you can switch the **Repository** at the top of the sheet, with same-group repositories listed first.

![Hoigung main window with sample worktree cards](/screenshots/en-window.png)

### Optional fields

- **Task Name**: Rename the auto-filled label if you want a clearer title (e.g. `Search Indexing`).
- **Context Links**: Attach up to 5 HTTP / HTTPS links with optional labels (e.g. `PRD`, `Design`, `Issue`, or a shared project tracker) so every fresh Codex chat starts with full business context and links can also be opened directly from the card menu (see [Context-Driven Workflow](/guide/context-workflow)).
- **Linked worktrees**: When one task spans multiple repositories in the same local Codex project, attach extra worktrees to the same card (see [Workspaces & multi-repo tasks](/guide/workspaces#workspaces--multi-repo-tasks)).
- **Pin / Favorite**: Keep the card at the top of the list or highlight it in **Favorites**.

## Duplicate from an existing card

When one task spans multiple repositories (such as frontend and backend), open an existing card's **…** menu and choose **Duplicate as New Card…**.

The new card keeps the task name and all context links, and selects the next available repository in the same group. After picking a worktree and saving, it appears right after the original with repository names shown in both the main window and menu bar.

## Open a Codex draft from the menu bar

1. Click the **Hoigung icon** in the menu bar (or press `⌃⌥H` if enabled in **Settings**).
2. Filter by group if needed and click a card.
3. Hoigung checks the worktree path and bound branch before opening. If the branch changed, Hoigung stops and warns you.
4. Codex opens a new draft prefilled with the worktree and link. Review and send manually.

> Prefer a CLI workflow (such as Codex CLI in your terminal)? Switch **Settings → Cards & Chats → Default Card Action** to **Copy Prompt to Clipboard**.
>
> Clicking a card still verifies the branch first, then copies the rendered prompt for pasting. The card **…** menu also keeps the opposite quick action (**Copy Prompt** / **Open in Codex**).

![Hoigung menu bar popover](/screenshots/en-popover.png)

## Organize cards

Right-click a card or open its **…** menu:

- **Pin**: Keep the card at the top of the main window and menu bar list.
- **Favorite**: Show the card under **Favorites** in the sidebar.
- **Archive**: Hide the card from active lists without removing the Git worktree, branch, or chat history. Restore it anytime from **Archived**.
