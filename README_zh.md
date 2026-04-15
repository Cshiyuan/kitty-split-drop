<p align="center">
  <img src="assets/banner.svg" alt="kitty-split-drop" width="840"/>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-macOS-000000?style=flat-square&logo=apple&logoColor=white" alt="macOS"/>
  <img src="https://img.shields.io/badge/lang-AppleScript-1E90FF?style=flat-square" alt="AppleScript"/>
  <img src="https://img.shields.io/badge/~35_lines-of_code-2ea44f?style=flat-square" alt="Lines"/>
  <img src="https://img.shields.io/badge/license-MIT-blue?style=flat-square" alt="MIT"/>
  <img src="https://img.shields.io/github/stars/Cshiyuan/kitty-split-drop?style=flat-square&color=yellow" alt="Stars"/>
</p>

<p align="center">
  <a href="README.md">English</a> | <b>中文</b>
</p>

---

## 解决什么问题

在 macOS 上，把文件夹拖到 Kitty 会**新开一个窗口**。没有任何配置可以改变这个行为。

**kitty-split-drop** 修复了它 — **一次拖拽，一个垂直分屏**。

## 架构

<p align="center">
  <img src="assets/architecture.svg" alt="架构图" width="840"/>
</p>

<details>
<summary><b>工作原理</b></summary>
<br/>

| 步骤 | 发生了什么 |
|------|-----------|
| 1 | 你将文件夹拖到 Dock 图标上，macOS 发送 `openFile` Apple Event 给 `KittySplit.app`。 |
| 2 | 应用通过 Unix socket（`/tmp/kitty-socket-*`）找到正在运行的 Kitty 实例。 |
| 3 | 发送 `kitten @ goto-layout splits` — 切换到唯一支持 `vsplit` 的布局。 |
| 4 | 发送 `kitten @ launch --type=window --location=vsplit --cwd=<path>` — 创建分屏。 |
| 5 | 通过 `tell application "kitty" to activate` 将 Kitty 切到前台。 |

全部逻辑约 **35 行 AppleScript**，通过 `osacompile` 编译为原生 `.app` 应用。

**技术栈：** `AppleScript` · `kitten` 远程控制 · `Unix sockets` · `osacompile`

</details>

## 快速开始

```bash
git clone https://github.com/Cshiyuan/kitty-split-drop.git
cd kitty-split-drop
./install.sh
```

安装脚本会：

| # | 操作 |
|---|------|
| 1 | 编译 `KittySplit.app` → `~/Applications/` |
| 2 | 在 `kitty.conf` 中添加 `allow_remote_control yes` |
| 3 | 在 `kitty.conf` 中添加 `listen_on unix:/tmp/kitty-socket` |
| 4 | 确保 `splits` 布局已启用 |

然后：

```
1. 重启 Kitty（listen_on 需要重启生效）
2. 把 KittySplit.app 从 ~/Applications 拖到 Dock
3. 搞定。
```

## 使用方法

从 Finder 拖任意文件夹到 Dock 上的 **KittySplit** 图标。

当前 Kitty 标签页出现新的垂直分屏，shell 工作目录为该文件夹，同时 Kitty 自动切到前台。

## 卸载

```bash
./uninstall.sh
```

移除 `KittySplit.app`。`kitty.conf` 的改动不会被清除（脚本会打印手动还原指引）。

## 为什么必须用 `splits` 布局？

Kitty 有多种布局管理器（`grid`、`tall`、`fat`、`splits` 等）。`--location=vsplit` 参数**只在 `splits` 布局下生效** — 其他布局会忽略它，按自身算法放置窗口。应用在创建分屏前先切到 `splits`，确保每次都是可预期的垂直分屏。

## 系统要求

- macOS
- [Kitty](https://sw.kovidgoyal.net/kitty/) 安装在 `/Applications/kitty.app`

---

<p align="center">
  <sub>MIT License &copy; 2026 <a href="https://github.com/Cshiyuan">Cshiyuan</a></sub>
</p>
