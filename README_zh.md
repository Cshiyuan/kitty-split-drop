# kitty-split-drop

拖拽文件夹到 Dock 图标，在 [Kitty](https://sw.kovidgoyal.net/kitty/) 中自动创建垂直分屏。


## 解决什么问题

在 macOS 上，把文件夹拖到 Kitty 会**新开一个窗口**。Kitty 没有配置项可以改变这个行为，无法直接在已有窗口中创建**分屏**。

## 工作原理

`kitty-split-drop` 创建一个轻量级的 macOS droplet 应用（KittySplit.app）：

1. 通过 macOS `openFile` Apple Event 接收拖入的文件夹
2. 通过 Unix socket（`/tmp/kitty-socket-*`）找到正在运行的 Kitty 实例
3. 切换到 `splits` 布局（`kitten @ goto-layout splits`）
4. 创建垂直分屏（`kitten @ launch --type=window --location=vsplit --cwd=<path>`）
5. 将 Kitty 切到前台

## 系统要求

- macOS
- [Kitty](https://sw.kovidgoyal.net/kitty/) 安装在 `/Applications/kitty.app`

## 安装

```bash
git clone https://github.com/Cshiyuan/kitty-split-drop.git
cd kitty-split-drop
./install.sh
```

安装脚本会：
- 编译 `KittySplit.app` 到 `~/Applications/`
- 在 `kitty.conf` 中添加 `allow_remote_control yes` 和 `listen_on unix:/tmp/kitty-socket`（如果尚未设置）
- 确保 `splits` 布局已启用

然后：
1. **重启 Kitty**（`listen_on` 配置需要重启生效）
2. 把 `KittySplit.app` 从 `~/Applications/` 拖到 Dock 栏

## 使用方法

从 Finder 拖任意文件夹到 Dock 上的 **KittySplit** 图标。

当前 Kitty 标签页会出现一个新的垂直分屏，shell 工作目录为该文件夹，同时 Kitty 会自动切到前台。

## 卸载

```bash
./uninstall.sh
```

会移除 `KittySplit.app`。`kitty.conf` 的改动需要手动还原（脚本会打印具体指引）。

## 为什么必须切换到 `splits` 布局？

Kitty 有多种布局管理器（`grid`、`tall`、`fat`、`splits` 等）。`--location=vsplit` 启动参数**只在 `splits` 布局下生效**——其他布局会忽略它，按自身算法放置窗口。应用在创建分屏前先切到 `splits`，确保每次都是可预期的垂直分屏。

## 许可证

[MIT](LICENSE)
