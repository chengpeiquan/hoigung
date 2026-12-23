# Hoigung

Hoigung（开工）是一款原生 macOS 菜单栏应用，点击卡片即可校验分支，并在 Codex 中预填对应 Git 工作树与业务上下文链接。

[官网](https://hoigung.chengpeiquan.com/zh) · [使用指南](https://hoigung.chengpeiquan.com/zh/guide) · [下载发布版](https://github.com/chengpeiquan/hoigung/releases) · [English](README.md)

![Hoigung](docs/public/screenshots/zh-window.png)

## 特性

- **一张卡片对应一个工作树**：按仓库与分组管理本地和远程 Git 工作树，从菜单栏或全局快捷键（如 `⌃⌥H`）随时切换。
- **打开前分支校验**：自动核对工作树路径与绑定分支，分支变更时及时拦截提醒。
- **上下文链接与开场白模板**：支持附加多条带标签的链接（PRD、设计稿、Issue、项目管理表），支持自定义 `{{context}}`、`{{worktree}}`、`{{branch}}` 变量，草稿仅预填不自动发送。
- **按仓库切换代码编辑器**：点击卡片上的 `</>` 用常用编辑器打开本地工作树，或用 Cursor、VS Code 打开 SSH 工作树，支持全局 / 分组 / 仓库三级覆盖。
- **配置保存在本机**：无需 Hoigung 账号，无遥测，支持简体中文 / English 切换，以及可选的 GitHub 新版本检查。

## 安装

需要 **macOS 26+**、**Git** 与 **Codex 桌面端**（仓库发现与历史对话使用 Codex CLI）。

1. 前往 [GitHub Releases](https://github.com/chengpeiquan/hoigung/releases/latest) 下载 `Hoigung.dmg`。
2. 将 **Hoigung** 拖入 **Applications（应用程序）** 后打开。

目前版本尚未做 Apple 签名与公证。若首次打开被 Gatekeeper 拦截，可在 **系统设置 → 隐私与安全性 → 仍要打开** 放行，或在核实下载来源后执行：

```sh
xattr -d com.apple.quarantine /Applications/Hoigung.app
```

### SSH 远程项目

1. 在 `~/.ssh/config` 中配置主机，核对主机指纹并确认可以免密连接。远程 Shell 的 `PATH` 中需要有 Git 和已配置认证的 Codex CLI。
2. 在 Codex 中将远程 Git 仓库添加为 SSH 项目。在 Hoigung 的「仓库」页面刷新，点击项目旁的「＋」选择工作树。
3. 点击卡片，按设置在远端新建草稿或复制开场白。新建草稿会在远端创建以卡片名称命名的会话，不自动发送消息。通过「… → 历史对话」可重新打开会话。

使用 `</>` 前，请在 Cursor 或 VS Code 中安装 Remote SSH 扩展，并确保 SSH 主机和端口与 Codex 一致。Hoigung 调用系统 SSH，不保存私钥或 API Key。

### 从源码编译

```sh
git clone https://github.com/chengpeiquan/hoigung.git
cd hoigung
xcodebuild -project Hoigung.xcodeproj -scheme Hoigung -configuration Release build
```

运行 `scripts/package-release.sh` 可生成 `Hoigung.dmg` 与 `Hoigung.zip`。

## 文档

完整文档与开场白在线试玩请访问 **[hoigung.chengpeiquan.com/zh](https://hoigung.chengpeiquan.com/zh/guide)**：

- [安装指南](https://hoigung.chengpeiquan.com/zh/guide)
- [创建卡片](https://hoigung.chengpeiquan.com/zh/guide/first-card)
- [上下文工作流](https://hoigung.chengpeiquan.com/zh/guide/context-workflow)
- [工作区与编辑器](https://hoigung.chengpeiquan.com/zh/guide/workspaces)
- [开场白模板](https://hoigung.chengpeiquan.com/zh/guide/templates)
- [适用场景与对比](https://hoigung.chengpeiquan.com/zh/guide/comparison)

## 许可证

[MIT](LICENSE) © 2026 [chengpeiquan](https://chengpeiquan.com)
