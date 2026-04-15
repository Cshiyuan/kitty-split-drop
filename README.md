# kitty-split-drop

Drag a folder onto a Dock icon to open a vertical split pane in [Kitty](https://sw.kovidgoyal.net/kitty/).


## The Problem

On macOS, dragging a folder to Kitty opens a **new OS window**. There's no built-in way to make it open a **split pane** in the existing window instead.

## How It Works

`kitty-split-drop` creates a lightweight macOS droplet app (KittySplit.app) that:

1. Receives the dropped folder via macOS `openFile` Apple Event
2. Finds the running Kitty instance through its Unix socket (`/tmp/kitty-socket-*`)
3. Switches to the `splits` layout via `kitten @ goto-layout splits`
4. Creates a vertical split via `kitten @ launch --type=window --location=vsplit --cwd=<path>`
5. Brings Kitty to the foreground

## Requirements

- macOS
- [Kitty](https://sw.kovidgoyal.net/kitty/) installed at `/Applications/kitty.app`

## Install

```bash
git clone https://github.com/Cshiyuan/kitty-split-drop.git
cd kitty-split-drop
./install.sh
```

The installer will:
- Compile `KittySplit.app` into `~/Applications/`
- Add `allow_remote_control yes` and `listen_on unix:/tmp/kitty-socket` to your `kitty.conf` (if not already set)
- Ensure the `splits` layout is enabled

Then:
1. **Restart Kitty** (`listen_on` requires restart)
2. Drag `KittySplit.app` from `~/Applications/` to your Dock

## Usage

Drag any folder from Finder onto the **KittySplit** icon in your Dock.

A new vertical split will appear in your current Kitty tab, with the shell starting in that folder. Kitty will automatically come to the foreground.

## Uninstall

```bash
./uninstall.sh
```

This removes `KittySplit.app`. The `kitty.conf` changes are left in place (instructions to revert are printed).

## Why `splits` Layout?

Kitty has multiple layout managers (`grid`, `tall`, `fat`, `splits`, etc.). The `--location=vsplit` launch option **only works with the `splits` layout** -- other layouts ignore it and use their own placement algorithm. The app switches to `splits` before creating the pane to ensure predictable vertical split behavior.

## License

[MIT](LICENSE)
