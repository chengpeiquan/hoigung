---
title: Create Cards
description: Create or duplicate worktree cards, understand where repositories and worktrees come from, and open Codex drafts from the menu bar.
order: 2
---

Open the Hoigung window, click **`+`** in the top-right toolbar of **All Worktrees** or any **group** (or press `⌘N`), and choose a repository (repositories known to Codex CLI appear automatically). Inside a group, **`+`** scopes to repositories in that group and opens the card sheet directly when the group has only one repository. You can also click **`+`** next to any repository in **Repositories**.

## Create a new card

In the card sheet, pick a **Worktree** (read from `git worktree list`). Hoigung fills in the card name automatically—click **Save** and you are done. When you have multiple repositories, you can also switch the **Repository** directly at the top of the sheet (repositories in the same group appear first).

![Hoigung main window with sample worktree cards](/screenshots/en-window.png)

### Optional fields

- **Task Name**: Rename the auto-filled label if you want a clearer title (e.g. `Search Indexing`).
- **Context Links**: Attach one or more HTTP / HTTPS links with optional labels (e.g. `PRD`, `Design`, `Issue`, or a shared project tracker) so every fresh Codex chat starts with full business context (leave blank if unused; see [Context-Driven Workflow](/guide/context-workflow)).
- **Pin / Favorite**: Keep the card at the top of the list or highlight it in **Favorites**.

### Discover repositories and assign groups

Add the project in Codex, then refresh **Repositories** in Hoigung. Choose **By project** to browse nested repositories and expand a repository to see its checked-out Git submodules. Switch to **By group** or search by repository name, path, project, group, or SSH host.

A local project can be a folder or a Git repository. Hoigung searches up to four levels below each root, expanding up to 256 directories breadth-first. It skips hidden folders, symlinks, and common dependency and build directories. Independent clones appear separately by path. Select linked Git worktrees under their repository.

Choose **… → Set Group…** next to a repository to assign a group such as `Web`, `Core`, or `Mobile`.

## Duplicate from an existing card

When a single task spans multiple repositories (such as frontend and backend repos in the same group), you don't need to re-enter the task name and context links:

1. Right-click an existing card or open its **…** menu, then choose **Duplicate as New Card…**.
2. Hoigung carries over the task name and all context links, and defaults to the next available repository in the same group (you can also pick any other repository at the top of the sheet).
3. Select the target worktree and click **Save**. The new card is inserted right after the original, and both the main window and menu bar display repository names so related cards stay side by side and easy to distinguish.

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
