---
title: 安装与首次打开
description: 在 macOS 26+ 安装 Hoigung、处理首次打开提示，或从源码编译。
order: 1
---

运行环境要求：

- **macOS 26 或更高版本**
- **Git**（本地仓库，或通过 SSH 访问的远程仓库）
- **Codex 桌面端**（仓库发现与历史对话查询使用 Codex CLI）

## 通过 DMG 安装

1. 前往 [GitHub Releases](https://github.com/chengpeiquan/hoigung/releases/latest) 下载 `Hoigung.dmg` 并双击打开。
2. 将 **Hoigung** 拖入 **Applications（应用程序）** 文件夹。
3. 从应用程序或启动台打开 **Hoigung**。

![Hoigung DMG 安装界面](/screenshots/dmg-install.png)

## 首次打开（未签名版本）

Hoigung 目前没有 Apple Developer ID 签名与公证。如果首次启动被 macOS Gatekeeper 拦截：

1. 前往 **系统设置 → 隐私与安全性**，在 **安全性** 区域点击 Hoigung 旁的 **仍要打开**。
2. 确认下载来源后，也可以在终端移除隔离属性并重新打开：

```sh
xattr -d com.apple.quarantine /Applications/Hoigung.app
```

## 从源码编译

本机使用 Xcode 编译的应用不会触发 Gatekeeper 拦截：

```sh
git clone https://github.com/chengpeiquan/hoigung.git
cd hoigung
xcodebuild -project Hoigung.xcodeproj -scheme Hoigung -configuration Release build
```

## 权限与基础设置

- **仓库位于「文稿（Documents）」**：系统弹窗时允许访问即可。如果此前点过拒绝，可在 **系统设置 → 隐私与安全性 → 文件与文件夹 → Hoigung** 中开启，再刷新仓库列表。
- **语言、快捷键与更新检查**：在侧栏 **设置** 中可切换简体中文 / English、配置全局快捷键（如 `⌃⌥H`），或开启每日检查 GitHub 新版本。
