---
title: 工作区、远程开发与编辑器
description: 切换 Codex 打开目录、使用 Workspace 仓库与多 Worktree 卡片、配置 SSH 远程开发，以及按仓库配置代码编辑器。
order: 4
---

## 复用所属 Codex 项目

目前的设计主要面向习惯在主力代码编辑器里看 Diff、在 Codex 里专注对话编码的工作方式。

Codex 里只需添加主仓库或上层父目录，不用把每个子 Worktree 都单独加为项目。同一项目下的多个任务对话集中在同一个 Codex 工作空间里，可以直接生效其顶层目录中的 `AGENTS.md`、Skills 和工程规范。

例如，在 Codex 中添加 `~/code` 后，点击 `~/code/acme-web` 的卡片，对话会归入 `code` 项目。默认开场白会标明目标 Worktree，项目内使用相对路径，项目外使用完整路径。

### 直接打开 Worktree

如果希望在 Codex 界面里直接查看某个子 Worktree 的 Git Diff、让命令在该目录内执行，可在 **设置 → 卡片与对话** 中开启 **直接在 Worktree 目录打开**。

由于 Hoigung 不会自动往 Codex 添加新项目，这个选项只对**已在 Codex 里单独添加为项目**的本地单 Worktree 卡片生效。

## Workspace 与多仓库

### 顶层目录与嵌套仓库

如果用顶层 Workspace 目录统一存放 `AGENTS.md`、Skills 和构建脚本，下面再放多个独立业务仓库和 Git 子模块，只需把顶层目录添加到 Codex。

点击子仓库卡片时，Codex 对话留在顶层项目内，开场白指向具体 Worktree；点击 `</>` 时，代码编辑器直接打开对应的子仓库 Worktree 目录。

### 目录配置示例

以常见的桌面客户端 + 服务端多仓库目录为例：

```text
acme-workspace/                        # 添加到 Codex（AGENTS.md、Skills 与脚本）
├── desktop/                           # 桌面客户端仓库（含子模块 packages/core）
│   └── .worktrees/billing-v2/         # 本次需求副本 → 选为主 Worktree
└── api/                               # 后端服务仓库
    └── .worktrees/billing-v2/         # 联调副本 → 加入关联 Worktree
```

- **主 Worktree**：选本次实际改动的任务副本（如 `desktop/.worktrees/billing-v2`）；只读源码时再选主目录（如 `desktop`）。一般不需要为最外层的 `acme-workspace` 建卡。
- **关联 Worktree**：同一需求需要同时改另一个仓库时再添加（如 `api/.worktrees/billing-v2`），单仓库任务留空即可。
- **子模块**：已经位于主 Worktree 目录内（如 `packages/core`）时，打开父目录即可访问，不需要重复关联。

### 单卡关联多个 Worktree

同一需求涉及同一个本地 Codex 项目下的多个仓库时，可在卡片的 **关联 Worktree** 中补充其他仓库与 Worktree。

打开前会统一校验各 Worktree 分支，非空开场白会自动附上关联 Worktree 目录，历史对话按主 Worktree 查找。用 VS Code 等兼容编辑器打开时会生成多根工作区。需要独立对话时，分别建卡即可。

## SSH 远程开发

在 Codex 中将远程 Git 仓库添加为 SSH 项目后，回到 Hoigung 的 **仓库** 页刷新，即可看到带网络图标与 `主机名 · 远端路径` 的远程项目，点击右侧 **`+`** 即可建卡。点击卡片同样会先校验远端路径与分支，再在远端新建草稿或复制开场白；在卡片的 **…** 菜单里可通过 **历史对话** 续聊远端会话。

使用前需要确认：

- **SSH 免密连接**：在 `~/.ssh/config` 中配置好主机、核对指纹并确认免密登录；远端 Shell 的 `PATH` 中需要有 Git 和已认证的 Codex CLI。Hoigung 调用系统 SSH，不保存私钥或 API Key。
- **远程编辑器**：点击 `</>` 需要 **VS Code**（或其他兼容 Remote SSH 扩展的编辑器），且 `~/.ssh/config` 中的主机和端口需与 Codex 一致。
- **Worktree 限制**：SSH 卡片目前仅支持单个 Worktree。

## 历史对话与新草稿

直接点击卡片会保留 Worktree 与上下文链接，开启空白上下文的新对话。需要续聊时，在卡片的 **…** 菜单里打开 **历史对话** 即可查看该 Worktree 的过往会话；在菜单栏弹窗切到 **最近对话** 可查看所有启用卡片的近期会话。

## 用代码编辑器打开 Worktree

点击卡片上的 **`</>`** 按钮（主窗口与菜单栏弹窗均支持），可在代码编辑器中打开对应 Worktree 目录。

Hoigung 会自动识别本机已安装的编辑器（VS Code、Zed、Xcode、Android Studio、Sublime Text 等），也可在 **设置 → 代码编辑器** 中选择其他 `.app`。其中，**多 Worktree 卡片**与 **SSH 远程 Worktree** 目前支持 **VS Code** 及兼容多根工作区 / Remote SSH 的编辑器。

编辑器配置按以下优先级生效：

1. **仓库级**：在 **仓库** 中打开目标仓库的 **…** 菜单，选择 **代码编辑器**。
2. **分组级**：右键左侧栏中的分组名，选择 **代码编辑器**。
3. **全局默认**：在 **设置 → 代码编辑器** 中设置。

常见配置方式：全局默认设为 **VS Code**，「移动端」分组设为 **Xcode**，分组内单独的 Android 仓库覆盖为 **Android Studio**。
