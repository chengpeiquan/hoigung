# Changelog

## v0.3.0

### Features

- Working on the same task across repositories? Choose **Duplicate as New Card…** from a card’s `…` menu to reuse its task name and context links. Hoigung suggests the next available repository in the same group and inserts the copy after the original. You can edit each card independently. Pinned cards still appear first.
- Switch repositories while creating or duplicating a card. Repositories in the same group appear first, and switching keeps your task name and links.
- Cards now show repository names in the main window and menu bar. The main window also shows the directory name for linked worktrees. Hover over the repository label to see the full path.

### Improvements and fixes

- When Codex opens directly in the target directory, the default prompt includes only context links. Without links, Codex opens a blank draft and **Copy Prompt** tells you how to add context. Custom templates are unchanged.
- The entire Back button in the menu bar’s chat history is now clickable.
- Build 4 fixes dark patches outside the rounded corners of the menu bar panel. If you installed Build 3, download and reinstall v0.3.0 to get the fix.
- The New Card menu now opens next to `+`. `⌘N` is active only in All Worktrees and group views.

---

### 新增功能

- 同一需求涉及多个仓库时，可从卡片的 `…` 菜单选择「复制为新卡片…」，复用任务名称和上下文链接。默认优先选中同分组的下一个可用仓库，保存后新卡片紧跟原卡片，两张卡片可独立编辑。置顶卡片仍排在最前面。
- 新增或复制卡片时可直接切换仓库。同分组仓库优先显示，切换后保留已填写的任务名称和上下文链接。
- 主窗口和菜单栏的卡片都显示仓库名，方便区分同名任务。主窗口还会显示独立工作树的目录名，悬停在仓库名上可查看完整路径。

### 优化与修复

- Codex 直接打开目标目录时，默认开场白只保留上下文链接。未添加链接时，Codex 会打开空白草稿，点击「复制开场白」会提示先添加链接。自定义模板保持不变。
- 修复了菜单栏历史对话页中点击返回按钮边缘无响应的问题。
- Build 4 修复了菜单栏面板四个圆角外侧出现方形暗影的问题。已安装 Build 3 的用户可重新下载并覆盖安装 v0.3.0。
- 新增卡片菜单现在紧邻 `+` 按钮弹出，`⌘N` 仅在「全部工作树」和分组页面生效。

## v0.2.0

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
