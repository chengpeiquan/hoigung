# Changelog

## Unreleased

### Features

- Create a card with `+` or `⌘N` in All Worktrees or a group. All Worktrees includes ungrouped repositories. Groups show only their own repositories and skip the picker when there’s just one.
- In Settings → Cards & Chats, choose whether clicking a card opens a Codex draft or copies the prompt for use in a terminal. Both actions check the worktree path and branch first. Use the card’s `…` menu for the other action.

### Improvements and fixes

- Click anywhere on a card to run its default action. Cards and controls now highlight on hover in the main window and menu bar panel.
- Creating a card in an ungrouped repository no longer creates a group named after the repository.
- Fixed the untranslated “Open” label for named context links in Simplified Chinese.

---

### 新增功能

- 在「全部工作树」或分组中，点击 `+` 或按 `⌘N` 即可新增卡片。「全部工作树」包含未分组仓库，分组内只列出本组仓库，只有一个仓库时直接打开新增卡片窗口。
- 在「设置 → 卡片与对话」中，可选择点击卡片时在 Codex 中新建草稿，或复制开场白到剪贴板供终端使用。两种操作都会先校验工作树路径和分支。临时使用另一种操作时，可从卡片的 `…` 菜单选择。

### 优化与修复

- 支持点击整张卡片执行默认操作，主窗口和菜单栏面板中的卡片与控件会在鼠标悬停时高亮。
- 在未分组仓库中新增卡片时，不再自动创建同名分组。
- 修复了简体中文界面中带名称的上下文链接菜单仍显示英文「Open」的问题。

## v0.1.0

### Features

- Manage Git worktrees across multiple repositories with groups, pinning, favorites, search, and archiving
- Quick-switch between worktrees from the macOS menu bar panel or a global keyboard shortcut
- Open a fresh Codex draft in the main repository or directly in a worktree with custom prompt templates and context links
- Resume recent Codex conversations for a worktree, or open it in VS Code, Cursor, Windsurf, or a custom editor
- Switch between English and Simplified Chinese UI, check for updates in-app, and keep all data local

Requires macOS 26+. This build is unsigned; see the [guide](https://hoigung.chengpeiquan.com/guide/) if macOS Gatekeeper blocks the first launch.

---

### 功能

- 跨仓库管理 Git 工作树，支持分组、置顶、收藏、搜索和归档
- 从 macOS 菜单栏小面板或通过全局快捷键快速切换工作树
- 以主仓库复用或直接打开工作树的方式启动 Codex 新草稿，自动填充开场白模板和上下文链接
- 查看并续聊同一工作树的 Codex 历史对话，或按仓库配置用 VS Code、Cursor、Windsurf 等编辑器打开目录
- 支持中英文界面切换与版本更新检查，所有数据仅保存在本地

需要 macOS 26 及以上版本。当前为未签名构建，首次打开如遇系统拦截请参考 [使用文档](https://hoigung.chengpeiquan.com/zh/guide/)。
