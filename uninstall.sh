#!/bin/bash
set -euo pipefail

APP_PATH="$HOME/Applications/KittySplit.app"

info() { printf '\033[1;34m==>\033[0m %s\n' "$1"; }
ok()   { printf '\033[1;32m  OK\033[0m %s\n' "$1"; }

if [[ -d "$APP_PATH" ]]; then
    rm -rf "$APP_PATH"
    ok "Removed $APP_PATH"
else
    info "KittySplit.app not found, nothing to remove."
fi

echo ""
info "Uninstall complete."
echo ""
echo "  Note: kitty.conf was not modified."
echo "  If you want to revert, manually remove these lines from ~/.config/kitty/kitty.conf:"
echo "    allow_remote_control yes"
echo "    listen_on unix:/tmp/kitty-socket"
echo ""
