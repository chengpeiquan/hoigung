---
title: Create Your First Card
description: Click New Card on launch, understand where repositories and worktrees come from, and open your first Codex draft.
order: 2
---

Open the Hoigung window, click **`+`** in the top-right toolbar of **All Worktrees** or any **group** (or press `⌘N`), and choose a repository (repositories known to Codex CLI appear automatically). Inside a group, **`+`** scopes to repositories in that group and opens the card sheet directly when the group has only one repository. You can also click **`+`** next to any repository in **Repositories**.

## Pick a worktree and save

In the card sheet, pick a **Worktree** (read from `git worktree list`). Hoigung fills in the card name automatically—click **Save** and you are done.

![Hoigung main window with sample worktree cards](/screenshots/en-window.png)

### Optional fields

- **Task Name**: Rename the auto-filled label if you want a clearer title (e.g. `Search Indexing`).
- **Context Links**: Attach one or more HTTP / HTTPS links with optional labels (e.g. `PRD`, `Design`, `Issue`, or a shared project tracker) so every fresh Codex chat starts with full business context (leave blank if unused; see [Context-Driven Workflow](/guide/context-workflow)).
- **Pin / Favorite**: Keep the card at the top of the list or highlight it in **Favorites**.

### Add other repositories & groups

If a repository is not in the menu yet, open **Repositories** in the sidebar and click **Add Local Repository…**. You can also assign a group (e.g. `Web`, `Core`, `Mobile`) to a repository via **… → Set Group…**.

## Open a Codex draft from the menu bar

1. Click the **Hoigung icon** in the menu bar (or press `⌃⌥H` if enabled in **Settings**).
2. Filter by group if needed and click a card.
3. Hoigung checks the worktree path and bound branch before opening. If the branch changed, Hoigung stops and warns you.
4. Codex opens a new draft prefilled with the worktree and link. Review and send manually.

> Prefer a CLI workflow (such as Codex CLI in your terminal)? Switch **Settings → Cards & Chats → Default Card Action** to **Copy Prompt to Clipboard**. Clicking a card still verifies the branch first, then copies the rendered prompt for pasting. The card **…** menu also keeps the opposite quick action (**Copy Prompt** / **Open in Codex**).

![Hoigung menu bar popover](/screenshots/en-popover.png)

## Organize cards

Right-click a card or open its **…** menu:

- **Pin**: Keep the card at the top of the main window and menu bar list.
- **Favorite**: Show the card under **Favorites** in the sidebar.
- **Archive**: Hide the card from active lists without removing the Git worktree, branch, or chat history. Restore it anytime from **Archived**.
